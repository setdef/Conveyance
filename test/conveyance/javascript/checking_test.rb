# frozen_string_literal: true

require_relative "../../typescript"
require_relative "../../new_texts"
require "open3"
require "tmpdir"

class CheckingTest < Minitest::Test
  include NewTexts

  VERSIONS = [PinnedTypeScript::SIX, PinnedTypeScript::SEVEN].freeze

  JS = "/** Pays.\n * @param {number} amount How much. */\nexport function pay(amount) {}\n"

  TS = "export function pay(amount: number): void;\n"

  CHECK = { compilerOptions: { checkJs: true } }.freeze

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "shops/shop")
  end

  def teardown = FileUtils.remove_entry(@folder)

  def keep(files)
    files.each do |file, settings|
      FileUtils.mkdir_p(File.dirname(File.join(@root, file)))
      File.write(File.join(@root, file), settings.is_a?(String) ? settings : JSON.generate(settings))
    end
  end

  # What has each version of TypeScript check each of the files, by the messages about
  # their comments. A file whose comment moves isn't there.
  def assert_checked(causes, files)
    declarations = files.keys.to_h { |file| [file.sub(/\.(m?)js\z/, '.d.\1ts'), TS] }
    VERSIONS.each do |typescript|
      reader = PinnedTypeScript::Reader.new(typescript, root: @root)
      plan = Conveyance::Plan.new(Conveyance::JavaScript.new(reader:), Conveyance::Sources.new(files.merge(declarations)), left: NOTHING_LEFT)
      found = plan.problems.to_h { |problem| problem.to_s.match(/\A([^:]+):.* (?:because of|depend on the settings in) (.+?)(?:, and Conveyance can't read all of those, since it reads only inside the project)?\. Move/).captures }

      assert_equal causes, found, typescript.path
    end
  end

  def test_reads_every_settings_file_as_typescript_does
    keep "package.json" => { scripts: { check: "tsc -p checked" } },
      "checked/jsconfig.json" => CHECK, "named/tsconfig.check.json" => CHECK.merge(files: ["shop.js"]),
      ".config/jsconfig.json" => "{ \"compilerOptions\": { \"checkJs\": true, }, // Ours.\n  \"include\": [\"../apart/**/*.js\"] }",
      "extending/tsconfig.json" => { extends: "@shop/settings" }, "node_modules/@shop/settings/package.json" => {}, "node_modules/@shop/settings/tsconfig.json" => CHECK,
      "allowed/jsconfig.json" => {}, "excluded/tsconfig.json" => CHECK.merge(exclude: ["shop.js"]),
      "other/package.json" => {}, "other/tsconfig.json" => CHECK.merge(include: ["../none"])
    files = %w[checked named apart/deep extending allowed excluded none].to_h { |folder| ["#{folder}/shop.js", JS] }

    assert_checked({ "checked/shop.js" => "checked/jsconfig.json", "named/shop.js" => "named/tsconfig.check.json", "apart/deep/shop.js" => ".config/jsconfig.json", "extending/shop.js" => "extending/tsconfig.json" }, files.merge("checked/shop.mjs" => JS))
  end

  def test_a_comment_in_a_file_counts_before_the_settings
    keep "jsconfig.json" => CHECK, "free/tsconfig.json" => { compilerOptions: { checkJs: false } }
    marks = { "no.js" => "// @ts-nocheck", "last.js" => "#!/usr/bin/env node\n// @ts-check\n/* Shop. */ // @TS-NoCheck later", "text.js" => "/* @ts-nocheck */", "below.js" => "export {};\n// @ts-nocheck" }

    assert_checked({ "text.js" => "jsconfig.json", "below.js" => "jsconfig.json" }, marks.transform_values { |mark| "#{mark}\n#{JS}" })
    assert_checked({ "free/a.js" => "@ts-check" }, "free/a.js" => "/// @ts-check\n#{JS}")
  end

  def test_settings_that_cannot_be_read_whole_can_have_every_file_checked
    keep "jsconfig.json" => { extends: "../settings.json", include: ["lib"] }
    File.write(File.join(@folder, "shops/settings.json"), JSON.generate(CHECK))

    assert_checked({ "shop.js" => "jsconfig.json" }, "shop.js" => JS)
    keep "jsconfig.json" => { extends: "../settings.json", compilerOptions: { checkJs: false } }

    assert_checked({}, "shop.js" => JS)
  end

  # What TypeScript's check of the project says, without the places, which a move
  # changes, and how the check ended.
  def mistakes(typescript)
    words, status = Open3.capture2e(Conveyance::JavaScript::NodeProgram.installed.path, File.join(typescript.path, "bin/tsc"), "-p", @root)
    "#{words.gsub(/\(\d+,\d+\)/, '')}exit status #{status.exitstatus}"
  end

  def test_the_check_of_a_project_finds_the_same_after_a_move
    files = {
      "checked/shop.js" => "/** A shop. */\nexport class Shop {\n  /** @param {number} amount */\n  pay(amount) { return amount.gone; }\n}\nnew Shop().pay(\"1\");\n",
      "checked/shop.d.ts" => "export class Shop {\n  /** Pays. */\n  pay(amount: number): void;\n}\n",
      "free/shop.js" => JS,
      "free/shop.d.ts" => TS,
    }
    settings = { compilerOptions: { checkJs: true, noEmit: true, types: [], lib: ["es5"] }, include: ["checked"] }
    VERSIONS.each do |typescript|
      keep files.merge("tsconfig.json" => settings)
      before = mistakes(typescript)
      plan = Conveyance::Plan.new(Conveyance::JavaScript.new(reader: PinnedTypeScript::Reader.new(typescript, root: @root)), Conveyance::Sources.new(files), left: NOTHING_LEFT)
      keep new_texts(plan)

      assert_equal [%w[Shop pay], []], [plan.moves.flat_map { |move| move.comment.names.map(&:to_s) }, plan.problems]
      assert_equal 2, before.scan("error TS").size, before
      assert_equal before, mistakes(typescript)
    end
  end

  # What the settings make of a comment with a link to each name.
  def lone_links(code, names)
    js = "import { Drawer, Coin } from \"./drawer.js\";\nfunction help() {}\n/** Pays. #{names.map { |name| "{@link #{name}}" }.join(' ')} */\nexport function pay() {}\n#{code}\n"
    ts = "import { Drawer, Coin } from \"./drawer.js\";\ndeclare function help(): void;\nexport function pay(): void;\n"
    VERSIONS.map do |typescript|
      language = Conveyance::JavaScript.new(reader: PinnedTypeScript::Reader.new(typescript, root: @root))
      Conveyance::Plan.new(language, Conveyance::Sources.new("shop.js" => js, "shop.d.ts" => ts), left: NOTHING_LEFT).problems.map { |problem| problem.to_s[/links to (\w+), which nothing else/, 1] }
    end.uniq
  end

  def test_a_name_that_only_a_link_uses_stops_where_typescript_reports_it
    keep "jsconfig.json" => { compilerOptions: { checkJs: true, noUnusedLocals: true } }

    assert_equal [%w[Drawer help]], lone_links("", %w[Drawer help pay Drawer])
    assert_equal [[]], lone_links("/** @type {Drawer} */\nlet drawer = { Coin };\nhelp();", %w[Drawer Coin help])
    keep "jsconfig.json" => CHECK

    assert_equal [[]], lone_links("", %w[Drawer])
    keep "jsconfig.json" => { compilerOptions: { noUnusedLocals: true } }

    assert_equal [[]], lone_links("", %w[Drawer])
  end

  def test_a_link_to_settings_outside_the_project_is_not_followed
    keep "package.json" => {}
    File.write(File.join(@folder, "shops/settings.json"), "{}")
    File.symlink("../settings.json", File.join(@root, "tsconfig.json"))

    assert_checked({ "shop.js" => "tsconfig.json" }, "shop.js" => JS)
  end

  # Those of a repository with many packages, whose projects are its folders.
  def test_settings_above_can_have_every_file_checked
    keep "../tsconfig.json" => {}, "../../jsconfig.json" => {}, "package.json" => {}

    assert_checked({ "shop.js" => "../tsconfig.json" }, "shop.js" => JS)
    keep "lib/tsconfig.json" => { compilerOptions: { checkJs: false } }

    assert_checked({ "shop.js" => "../tsconfig.json" }, "shop.js" => JS, "lib/shop.js" => JS)
    keep "jsconfig.json" => { compilerOptions: { checkJs: false } }

    assert_checked({}, "shop.js" => JS)
    keep "till/jsconfig.json" => CHECK

    assert_checked({ "till/shop.js" => "till/jsconfig.json" }, "till/shop.js" => JS)
  end

  def test_what_is_above_a_repository_does_not_count
    keep "../../tsconfig.json" => CHECK, "../jsconfig.json" => CHECK, "../.git" => "gitdir: elsewhere", "package.json" => {}

    assert_checked({ "shop.js" => "../jsconfig.json" }, "shop.js" => JS)
    keep ".git/HEAD" => ""

    assert_checked({}, "shop.js" => JS)
  end

  def test_a_script_can_have_every_file_checked
    keep "package.json" => { scripts: { check: "tsc --noEmit --allowJs --checkJs lib/*.js" } }

    assert_checked({ "shop.js" => "package.json" }, "shop.js" => JS)
  end
end
