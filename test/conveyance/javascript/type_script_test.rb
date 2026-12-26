# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "tmpdir"

class TypeScriptTest < Minitest::Test
  ADVICE = "Conveyance reads jsdoc comments with TypeScript 4.9 to 6.0. Install it there: npm install --save-dev typescript@6"

  NONE = "there is no TypeScript in the project's node_modules folder, and Conveyance can't use one in another place yet. #{ADVICE}".freeze

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "shop")
    FileUtils.mkdir_p(File.join(@root, "node_modules"))
  end

  def teardown = FileUtils.remove_entry(@folder)

  def install(version, folder = "shop/node_modules/typescript")
    FileUtils.mkdir_p(File.join(@folder, folder))
    File.write(File.join(@folder, folder, "package.json"), JSON.generate(name: "typescript", version:))
  end

  def path = Conveyance::JavaScript::TypeScript.new(root: @root).path

  def refusal = assert_raises(Conveyance::Unready) { path }.message

  def test_finds_a_version_that_has_the_javascript_api
    %w[4.9.5 5.9.3 6.0.3 6.1.0-beta].each do |version|
      install(version)

      assert_equal File.join(@root, "node_modules/typescript/lib/typescript.js"), path, version
    end
  end

  def test_names_a_version_that_does_not_have_it
    %w[4.8.4 7.0.0-dev.20260101 7.1.2].each do |version|
      install(version)

      assert_equal "TypeScript #{version} is in the project's node_modules folder, and Conveyance can't use that version yet. #{ADVICE}", refusal
    end
  end

  def test_says_how_to_get_one_when_there_is_none
    assert_equal NONE, refusal
  end

  def test_takes_none_from_outside_the_project
    install("6.0.3", "typescript")
    File.symlink("../../typescript", File.join(@root, "node_modules/typescript"))

    assert_equal NONE, refusal
  end

  def test_takes_one_that_a_link_in_the_project_leads_to
    install("6.0.3", "shop/node_modules/.pnpm/typescript")
    File.symlink(".pnpm/typescript", File.join(@root, "node_modules/typescript"))

    assert_equal File.join(@root, "node_modules/typescript/lib/typescript.js"), path
  end
end
