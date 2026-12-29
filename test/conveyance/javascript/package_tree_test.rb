# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "tmpdir"
require "minitest/mock"

class PackageTreeTest < Minitest::Test
  LAYOUT = Conveyance::JavaScript::Kind.new.layout

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "shop")
    keep("package.json")
  end

  def teardown = FileUtils.remove_entry(@folder)

  def keep(*files)
    files.each do |file|
      FileUtils.mkdir_p(File.dirname(File.join(@root, file)))
      File.write(File.join(@root, file), "// #{file}")
    end
  end

  def link(to, from) = File.symlink(to, File.join(@root, from))

  def texts(*left) = LAYOUT.read(Conveyance::Project.new(@root, leave: left)).sources.to_h

  def error = LAYOUT.read(Conveyance::Project.new(@root, leave: [])).unread.map { |file| file.problem.to_s }.sort

  def test_reads_each_file_that_has_declarations_beside_it
    pairs = %w[till.js till.d.ts lib/a.mjs lib/a.d.mts lib/b/c.cjs lib/b/c.d.cts lib/d.jsx lib/d.d.ts dist/e.js dist/e.d.ts]
    keep(*pairs, "lone.js", "types.d.ts", "f.mjs", "f.d.ts", "g.ts", "g.d.ts", "notes.md")

    assert_equal pairs.sort, texts.keys.sort
    assert_equal "// lib/a.mjs", texts.fetch("lib/a.mjs")
  end

  def test_leaves_out_what_is_installed_hidden_or_another_project
    keep("node_modules/a.js", "node_modules/a.d.ts", "lib/node_modules/a.js", "lib/node_modules/a.d.ts", ".cache/a.js", ".cache/a.d.ts", "packages/till/a.js", "packages/till/a.d.ts", "packages/till/package.json")
    link("gone.js", "lib/linked.js")

    assert_empty texts
  end

  def test_leaves_out_what_other_package_managers_installed
    keep("vendor/bundle/gems/till/a.js", "vendor/bundle/gems/till/a.d.ts", "vcpkg_installed/a.js", "vcpkg_installed/a.d.ts")

    assert_empty texts
  end

  def test_does_not_look_where_a_link_named_node_modules_leads
    link(@folder, "node_modules")

    assert_empty texts
  end

  def test_refuses_what_leads_out_of_the_project
    keep("a.d.ts", "c.js")
    File.write(File.join(@folder, "secret.js"), "")
    link("../secret.js", "a.js")
    link("../secret.js", "c.d.ts")
    link("..", "lib")

    assert_equal ["a.js: a link to a file outside the project. Remove the link.", "c.d.ts: a link to a file outside the project. Remove the link.", "lib: a link to a folder outside the project. Remove the link."], error
  end

  def test_reads_a_file_that_a_link_in_the_project_leads_to_once
    keep("lib/a.js", "lib/a.d.ts", "b.d.ts")
    link("lib/a.js", "b.js")
    link("lib", "other")

    assert_equal %w[lib/a.d.ts lib/a.js], texts.keys.sort
  end

  def test_reads_no_pair_with_a_file_that_is_left_alone
    keep("a.js", "a.d.ts", "b.js", "b.d.ts", "c.js", "c.d.ts", "c.jsx", "vendor/d.js", "vendor/d.d.ts")
    File.binwrite(File.join(@root, "vendor/d.js"), "\xFF")
    link(@folder, "vendor/outside")

    assert_equal %w[c.d.ts c.jsx], texts("a.js", "b.d.ts", "c.js", "vendor").keys.sort
    assert_empty texts(".")
  end

  def test_names_each_file_that_it_cannot_read
    keep("a.js", "a.d.ts")
    %w[a.js a.d.ts].each { |file| File.binwrite(File.join(@root, file), "\xFF") }

    assert_equal ["a.d.ts: not valid UTF-8. Save it as UTF-8.", "a.js: not valid UTF-8. Save it as UTF-8."], error
  end

  def test_says_when_the_root_cannot_be_listed
    refusing = -> (path) { raise(Errno::EACCES, path) }

    assert_equal([".: #{Errno::EACCES.new.message}. Fix that."], Dir.stub(:children, refusing) { error })
  end

  def test_a_folder_with_a_manifest_is_a_root
    assert_equal [true, false], [LAYOUT.root?(@root), LAYOUT.root?(@folder)]
  end
end
