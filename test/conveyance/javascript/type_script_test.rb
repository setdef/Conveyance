# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "tmpdir"

class TypeScriptTest < Minitest::Test
  ADVICE = "Conveyance reads jsdoc comments with TypeScript 4.9 to 6.0, or with 7.1 or a later 7. A project that has none of them can add one with its package manager, as in npm install --save-dev typescript@7"

  NONE = "there is no TypeScript in the project's node_modules folder or in one above it, and no .pnp.cjs file there leads to it. Install the project's packages. #{ADVICE}".freeze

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

  def facts(users: [File.stat(@folder).uid])
    Conveyance::JavaScript::TypeScript.new(surroundings: Conveyance::JavaScript::Surroundings.new(root: @root, above: [Pathname(@folder)], owners: Conveyance::JavaScript::Owners.new(ids: users))).facts
  end

  def path = facts.fetch(:folder)

  def refusal(...) = assert_raises(Conveyance::Unready) { facts(...) }.message

  def test_finds_a_version_that_it_can_ask
    %w[6.0.3 7.1.2].each do |version|
      install(version)

      assert_equal File.join(@root, "node_modules/typescript"), path, version
    end
  end

  def test_names_a_version_that_it_cannot_ask
    %w[4.8.4 7.0.2].each do |version|
      install(version)

      assert_equal "TypeScript #{version} is in #{@root}/node_modules/typescript, and Conveyance can't use that version. #{ADVICE}", refusal
    end
  end

  def test_starts_it_from_its_folder_alone
    install("6.0.3")

    assert_equal({ folder: File.join(@root, "node_modules/typescript"), library: nil, programs: {} }, facts)
  end

  def test_says_how_to_get_one_when_there_is_none
    assert_equal NONE, refusal
  end

  # A repository with many packages has it at its root.
  def test_takes_the_nearest_one_above
    install("6.0.3", "node_modules/typescript")

    assert_equal File.join(@folder, "node_modules/typescript"), path
    install("4.8.4")

    assert_includes refusal, "TypeScript 4.8.4 is in #{@root}"
  end

  # Its program would run as the person who runs Conveyance.
  def test_passes_over_one_above_that_another_user_put_there
    install("6.0.3", "node_modules/typescript")

    assert_equal NONE, refusal(users: [])
  end

  # pnpm keeps each package in one place, which can be outside the project.
  def test_takes_one_that_a_link_leads_to
    install("6.0.3", "store/typescript")
    File.symlink("../../store/typescript", File.join(@root, "node_modules/typescript"))

    assert_equal File.join(@root, "node_modules/typescript"), path
  end

  # Yarn's table of a repository whose root uses the TypeScript in `location`.
  def keep_table(location, folder = @folder)
    root = { packageLocation: "./", packageDependencies: [["typescript", "npm:1"]] }
    typescript = { packageLocation: location, packageDependencies: [["typescript", "npm:1"]] }
    File.write(File.join(folder, ".pnp.cjs"), "")
    File.write(File.join(folder, ".pnp.data.json"), JSON.generate(packageRegistryData: [[nil, [[nil, root]]], ["typescript", [["npm:1", typescript]]]]))
  end

  def test_takes_the_nearest_whichever_way_it_is_kept
    install("6.0.3", "node_modules/typescript")
    install("5.9.3", "kept/typescript")
    keep_table("./kept/typescript/", @folder)

    assert_equal File.join(@folder, "node_modules/typescript"), path
    FileUtils.rm_r(File.join(@folder, "node_modules/typescript"))

    assert_equal File.join(@folder, "kept/typescript"), path
    keep_table("../kept/typescript/", @root)
    install("6.0.3", "node_modules/typescript")

    assert_equal File.join(@folder, "kept/typescript"), path
  end

  def test_passes_over_a_table_that_leads_nowhere
    keep_table("./gone/typescript/")

    assert_equal NONE, refusal
  end
end
