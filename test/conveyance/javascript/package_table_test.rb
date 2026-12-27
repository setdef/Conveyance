# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "tmpdir"

class PackageTableTest < Minitest::Test
  ROOT = File.expand_path("/work")

  # A table with each package's name, version, folder, and what it uses.
  def table(*packages, folder: ROOT)
    data = packages.map { |name, version, location, uses| [name, [[version, { packageLocation: location, packageDependencies: uses.to_a }]]] }
    Conveyance::JavaScript::PackageTable.from(JSON.generate(packageRegistryData: data), folder:)
  end

  def typescript(version, uses = {}) = ["typescript", version, "./kept/#{version}/", uses]

  def test_a_project_has_the_typescript_that_it_uses
    table = table([nil, nil, "./", { "typescript" => "5" }], ["till", "till", "./packages/till/", { "typescript" => %w[compiler 6] }], typescript("5"), ["compiler", "6", "./kept/6/", {}])

    assert_equal File.join(ROOT, "kept/6"), table.typescript_of(File.join(ROOT, "packages/till")).folder
    assert_equal File.join(ROOT, "kept/5"), table.typescript_of(ROOT).folder
  end

  def test_a_project_without_one_has_that_of_the_nearest_folder_above
    table = table([nil, nil, "./", { "typescript" => "5" }], ["shop", "shop", "./shop/", { "typescript" => "6" }], ["till", "till", "./shop/till/", { "typescript" => nil }], ["typescript", "5", "./kept/5/", {}], ["compiler", "6", "./kept/6/", {}])
    versions = %w[shop/till other].map { |path| table.typescript_of(File.join(ROOT, path)).folder }

    assert_equal [File.join(ROOT, "kept/5")] * 2, versions
  end

  def test_no_project_has_one_that_the_table_lacks
    assert_nil table([nil, nil, "./", { "rollup" => "4" }], ["typescript", "6", "./kept/6/", {}]).typescript_of(ROOT)
  end

  def test_has_the_packages_that_typescript_uses
    table = table([nil, nil, "./", { "typescript" => "7" }], typescript("7", "@typescript/typescript-any" => "7", "missing" => nil, "unlisted" => "1"), ["@typescript/typescript-any", "7", "./kept/program/", {}])

    assert_equal({ "@typescript/typescript-any" => File.join(ROOT, "kept/program") }, table.typescript_of(ROOT).programs)
  end

  # What npm:@typescript/typescript6 installs, for a project that also has version 7.
  def test_follows_the_package_that_only_leads_to_another
    table = table([nil, nil, "./", { "typescript" => "shell" }], typescript("shell", "@typescript/old" => %w[library 6]), ["library", "6", "./kept/6/", {}])

    assert_equal File.join(ROOT, "kept/6"), table.typescript_of(ROOT).folder
  end

  def test_a_package_can_be_in_a_zip_file
    Dir.mktmpdir do |folder|
      File.write(File.join(folder, "six.zip"), "")
      kept = %w[./six.zip/node_modules/typescript/ ./seven.zip/node_modules/typescript/].map do |location|
        table([nil, nil, "./", { "typescript" => "6" }], ["typescript", "6", location, {}], folder:).typescript_of(folder)
      end

      assert_equal [Conveyance::JavaScript::ZippedInstallation.new(folder: Conveyance::JavaScript::ZippedFolder.new(archive: File.join(folder, "six.zip"), name: "node_modules/typescript")), Conveyance::JavaScript::Installation.new(folder: File.join(folder, "seven.zip/node_modules/typescript"), programs: {})], kept
    end
  end
end
