# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "tmpdir"

class PlugAndPlayTest < Minitest::Test
  # A table in which the project in the folder it's in uses TypeScript.
  TABLE = <<~JSON
    {
      "__info": ["Don't touch C:\\\\till, or \\"risk\\" it."],
      "packageRegistryData": [
        [null, [[null, { "packageLocation": "./", "packageDependencies": [["typescript", "npm:6"]] }]]],
        ["typescript", [["npm:6", { "packageLocation": "./é/typescript/", "packageDependencies": [] }]]]
      ]
    }
  JSON

  # The table as Yarn writes it into its file: a string in JavaScript, with each line
  # but the last continued.
  INLINE = "'#{TABLE.chomp.gsub(/[\\'\n]/) { |character| "\\#{character}" }}'".freeze

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @file = File.join(@folder, ".pnp.cjs")
  end

  def teardown = FileUtils.remove_entry(@folder)

  def found(code)
    File.write(@file, code)
    Conveyance::JavaScript::PlugAndPlay.new(file: @file).typescript_of(@folder)&.folder
  end

  def test_reads_the_table_that_each_version_of_yarn_writes_into_the_file
    ["const RAW_RUNTIME_STATE =\n#{INLINE};\nrun('it');", "return hydrateRuntimeState(JSON.parse(#{INLINE}), {});"].each do |code|
      assert_equal File.join(@folder, "é/typescript"), found("#!/usr/bin/env node\n'use strict';\n#{code}\n")
    end
  end

  # As Git can have a committed file on Windows.
  def test_reads_a_file_whose_lines_end_as_windows_ends_them
    code = "const RAW_RUNTIME_STATE =\n#{INLINE};\n".gsub("\n", "\r\n")

    assert_equal File.join(@folder, "é/typescript"), found(code)
  end

  # A string in JavaScript needn't continue on further lines.
  def test_reads_a_table_that_is_on_one_line
    table = JSON.generate(JSON.parse(TABLE)).gsub(/[\\']/) { |character| "\\#{character}" }

    assert_equal File.join(@folder, "é/typescript"), found("const RAW_RUNTIME_STATE =\n'#{table}';\n")
  end

  def test_reads_a_table_that_is_in_a_file_beside_it
    File.write(File.join(@folder, ".pnp.data.json"), TABLE)

    assert_equal File.join(@folder, "é/typescript"), found("run('it');")
  end

  def test_reads_utf_8_whatever_the_system_has
    was = Encoding.default_external
    verbose = $VERBOSE
    $VERBOSE = nil
    Encoding.default_external = Encoding::US_ASCII

    test_reads_a_table_that_is_in_a_file_beside_it
    FileUtils.rm(File.join(@folder, ".pnp.data.json"))
    test_reads_the_table_that_each_version_of_yarn_writes_into_the_file
  ensure
    Encoding.default_external = was
    $VERBOSE = verbose
  end

  def test_says_what_to_do_about_a_file_of_another_package_manager
    error = assert_raises(Conveyance::Unready) { found("const registry = {}") }

    assert_equal "Conveyance doesn't run #{@file}, and can't read in it where TypeScript is. Have your package manager put the project's packages in a node_modules folder instead", error.message
  end
end
