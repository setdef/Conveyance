# frozen_string_literal: true

require_relative "../../typescript"
require "tmpdir"

class CheckingTest < Minitest::Test
  VERSIONS = [PinnedTypeScript::SIX, PinnedTypeScript::SEVEN].freeze

  JS = "/** Pays.\n * @param {number} amount How much. */\nexport function pay(amount) {}\n"

  TS = "export function pay(amount: number): void;\n"

  CHECK = { compilerOptions: { checkJs: true } }.freeze

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "shop")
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
      plan = Conveyance::Plan.new(Conveyance::JavaScript.new(reader:), Conveyance::Sources.new(files.merge(declarations)))
      found = plan.problems.to_h { |problem| problem.to_s.match(/\A([^:]+):.* because of (.+?)\. Move/).captures }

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
    File.write(File.join(@folder, "settings.json"), JSON.generate(CHECK))

    assert_checked({ "shop.js" => "jsconfig.json" }, "shop.js" => JS)
    keep "jsconfig.json" => { extends: "../settings.json", compilerOptions: { checkJs: false } }

    assert_checked({}, "shop.js" => JS)
  end

  # What TypeScript's check of the project says, without the places, which a move
  # changes.
  def mistakes(typescript)
    IO.popen([Conveyance::JavaScript::NodeProgram.installed.path, File.join(typescript.path, "bin/tsc"), "-p", @root], &:read).gsub(/\(\d+,\d+\)/, "")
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
      plan = Conveyance::Plan.new(Conveyance::JavaScript.new(reader: PinnedTypeScript::Reader.new(typescript, root: @root)), Conveyance::Sources.new(files))
      keep plan.changes

      assert_equal [%w[Shop pay], []], [plan.moves.map { |move| move.comment.name.to_s }, plan.problems]
      assert_equal 2, before.scan("error TS").size, before
      assert_equal before, mistakes(typescript)
    end
  end

  def test_a_link_to_settings_outside_the_project_is_not_followed
    keep "package.json" => {}
    File.write(File.join(@folder, "settings.json"), "{}")
    File.symlink("../settings.json", File.join(@root, "tsconfig.json"))

    assert_checked({ "shop.js" => "tsconfig.json" }, "shop.js" => JS)
  end

  def test_a_script_can_have_every_file_checked
    keep "package.json" => { scripts: { check: "tsc --noEmit --allowJs --checkJs lib/*.js" } }

    assert_checked({ "shop.js" => "package.json" }, "shop.js" => JS)
  end
end
