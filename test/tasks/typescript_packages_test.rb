# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/typescript_packages"

class TypeScriptPackagesTest < Minitest::Test
  def setup
    @folder = Dir.mktmpdir
    keep("compiler", "typescript", "index.js")
    keep("program", "@typescript/typescript-any", "lib/tsc")
  end

  def teardown = FileUtils.remove_entry(@folder)

  def keep(folder, name, file)
    path = File.join(@folder, folder, file)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, "")
    File.write(File.join(@folder, folder, "package.json"), JSON.generate(name:, version: "7.1.2"))
  end

  def packages = TypeScriptPackages.new([File.join(@folder, "compiler"), File.join(@folder, "program")], cache: File.join(@folder, "cache"))

  def test_installs_each_package_under_its_name
    packages.install(@folder)

    assert_path_exists File.join(@folder, "node_modules/typescript/index.js")
    assert_path_exists File.join(@folder, "node_modules/@typescript/typescript-any/lib/tsc")
  end

  def test_keeps_one_project_for_each_version
    folder = packages.folder
    FileUtils.rm(File.join(@folder, "compiler/index.js"))

    assert_equal [folder, File.join(@folder, "cache/7.1.2/node_modules/typescript")], [packages.folder, folder]
    assert_path_exists File.join(folder, "index.js")
    assert_equal ["7.1.2"], Dir.children(File.join(@folder, "cache"))
  end

  def test_takes_the_project_that_another_process_was_faster_with
    slow = packages
    slow.define_singleton_method(:install) do |root|
      super(root)
      TypeScriptPackages.new(@folders, cache: @cache).folder
    end

    assert_path_exists File.join(slow.folder, "index.js")
  end

  def test_fails_when_a_package_cannot_be_copied
    FileUtils.rm_r(File.join(@folder, "program"))

    assert_raises(Errno::ENOENT) { packages.folder }
  end

  def test_the_versions_are_those_that_the_tests_need
    assert_equal %w[6 7], TypeScriptPackages.pinned.map { |typescript| typescript.version[/\d+/] }
  end
end
