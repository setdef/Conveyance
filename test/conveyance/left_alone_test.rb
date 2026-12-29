# frozen_string_literal: true

require_relative "../test_helper"
require "minitest/mock"
require "tmpdir"

class LeftAloneTest < Minitest::Test
  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "shop")
    Dir.mkdir(@root)
    @project = Conveyance::Project.new(@root, leave: [])
  end

  def teardown = FileUtils.remove_entry(@folder)

  def keep(*files, text: "")
    files.each do |file|
      path = File.join(@root, file)
      FileUtils.mkdir_p(File.dirname(path))
      File.binwrite(path, text)
    end
  end

  def link(to, from) = File.symlink(to, File.join(@root, from))

  def left(*paths) = Conveyance::LeftAlone.new(paths, root: @root)

  def read(*paths, declaring: [], &)
    project = Conveyance::Project.new(@root, leave: paths)
    project.read("lib/**/*.rb", "sig/**/*.rbs", folders: %w[lib sig], declaring:, &).sources.map { |file, _text| file }.sort
  end

  def refusals(*paths) = assert_raises(Conveyance::FileError) { read(*paths) }.message.lines(chomp: true)

  def alone?(paths, file) = left(*paths).include?(file)

  def test_takes_files_and_folders
    keep("lib/a.rb", "lib/vendor/b.rb", "lib/vendor/deep/c.rb", "lib/vendors.rb")

    assert alone?(%w[lib/a.rb], "lib/a.rb")
    assert alone?(%w[./lib/vendor/], "lib/vendor/deep/c.rb")
    assert alone?(%w[.], "lib/a.rb")
    refute alone?(%w[lib/vendor], "lib/vendors.rb")
    refute alone?([], "lib/a.rb")
  end

  # What the settings of a documentation tool leave out.
  LeftOut = Data.define(:files) do
    def include?(file) = files.include?(file)
  end

  def test_takes_what_the_settings_of_another_tool_leave_out_too
    keep("lib/a.rb", "lib/b.rb", "lib/c.rb", "sig/.keep")
    project = Conveyance::Project.new(@root, leave: %w[lib/a.rb]).without([LeftOut.new(files: %w[lib/b.rb])])

    assert_equal [true, true, false], %w[lib/a.rb lib/b.rb lib/c.rb].map { |file| project.left.include?(file) }
    assert_equal %w[lib/c.rb], project.read("lib/**/*.rb", folders: %w[lib], declaring: []).sources.map(&:first)
  end

  def test_a_name_is_not_a_pattern
    keep("lib/[a]/b.rb", "lib/a/b.rb", "lib/c.rb")

    assert alone?(["lib/[a]"], "lib/[a]/b.rb")
    refute alone?(["lib/[a]"], "lib/a/b.rb")
    refute alone?(["lib/*"], "lib/c.rb")
  end

  def test_a_file_that_is_not_there_is_in_a_folder_that_is
    keep("sig/generated/a.rbs")

    assert alone?(%w[sig/generated], "sig/generated/b.rbs")
    refute alone?(%w[sig/later], "sig/later/b.rbs")
  end

  def test_counts_for_a_path_through_a_link
    keep("vendor/shop/deep/a.rb", "lib/b.rb")
    link("../vendor/shop/deep/a.rb", "lib/a.rb")
    link("../vendor/shop/deep", "lib/deep")
    link("lib", "other")
    link("../lib/b.rb", "vendor/b.rb")

    assert alone?(%w[vendor/shop], "lib/a.rb")
    assert alone?(%w[vendor/shop], "lib/deep/a.rb")
    assert alone?(%w[other], "lib/b.rb")
    assert alone?(%w[vendor], "vendor/b.rb")
    refute alone?(%w[vendor], "lib/b.rb")
  end

  def test_a_link_that_leads_nowhere_in_a_folder_is_in_it
    keep("vendor/a.rb")
    link("gone", "vendor/b.rb")

    assert alone?(%w[vendor], "vendor/b.rb")
  end

  def test_reads_no_file_that_is_left_alone
    keep("lib/a.rb", "sig/a.rbs")
    keep("lib/vendor/b.rb", "sig/generated/b.rbs", text: "\xFF")

    assert_equal %w[lib/a.rb sig/a.rbs], read("lib/vendor", "sig/generated")
  end

  def test_reads_a_file_left_alone_that_says_what_is_declared_when_it_can
    keep("lib/.keep", "sig/generated/a.rbs")
    keep("sig/generated/b.rbs", text: "\xFF")

    assert_equal %w[sig/generated/a.rbs], read("sig/generated", declaring: ["sig/**/*.rbs"])
  end

  def test_looks_for_no_link_and_no_folder_in_what_is_left_alone
    keep("lib/vendor/a.rb", "sig/.keep")
    link(@folder, "lib/vendor/outside")

    assert_empty read("lib/vendor")
    assert_empty read("lib")
  end

  def test_a_path_that_is_not_there_is_no_problem
    keep("lib/.keep", "sig/.keep")

    assert_empty read("sig/generated", "lib/a.rb", "lib/*.rb")
  end

  def test_looks_at_nothing_on_disk_when_nothing_is_left_alone
    looking = -> (*) { flunk "looked on disk" }

    Conveyance::PathSet.stub(:new, looking) { refute left.include?("lib/a.rb") }
  end

  # As when a file goes away between two looks at it.
  def test_a_path_that_the_system_cannot_follow_is_reached_by_none
    path = Pathname(@root)
    keep("lib/a.rb")

    path.stub(:realpath, -> { raise Errno::ENOENT }) do
      assert_equal false, Conveyance::PathSet.new([]).reach?(path)
    end
  end

  def test_says_what_is_wrong_with_every_path
    keep("lib/.keep", "sig/.keep")
    link(@folder, "outside")
    settings = Conveyance::Settings::FILE

    assert_equal [
      "#{settings}: ../elsewhere leads out of the project. Name a file or folder in it.",
      "#{settings}: \"/tmp\" isn't a path from the project's root. Name a file or folder in the project.",
      "#{settings}: \"\" isn't a path from the project's root. Name a file or folder in the project.",
      "#{settings}: leave has outside: a link to a file or folder outside the project. Remove the link.",
    ], refusals("../elsewhere", "/tmp", "", "outside")
  end

  # Where capitals don't count, `Lib` finds the folder `lib`. Elsewhere it isn't there.
  def test_a_path_with_other_capitals_is_a_problem_where_it_finds_something
    keep("lib/a.rb", "sig/.keep")
    expected = File.exist?(File.join(@root, "LIB")) ? ["#{Conveyance::Settings::FILE}: leave has LIB: not spelled as the file or folder is. Write its name as it is on disk."] : []
    found = begin
      read("LIB")
      []
    rescue Conveyance::FileError => error
      error.message.lines(chomp: true)
    end

    assert_equal(expected, found)
  end

  def test_passes_over_a_file_left_alone_that_the_block_cannot_read
    keep("lib/.keep", "sig/a.rbs", "sig/b.rbs")
    refusing = -> (sources) { sources.any? { |file, _text| file == "sig/b.rbs" } && raise(Conveyance::FileError.about("sig/b.rbs", "not text")) }

    assert_equal %w[sig/a.rbs], read("sig", declaring: ["sig/**/*.rbs"], &refusing)
  end
end
