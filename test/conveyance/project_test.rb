# frozen_string_literal: true

require_relative "../test_helper"
require "tmpdir"

class ProjectTest < Minitest::Test
  def setup
    @folder = Dir.mktmpdir
    @root = File.join(@folder, "shop")
    @project = Conveyance::Project.new(@root)
  end

  def teardown = FileUtils.remove_entry(@folder)

  def keep(file, text)
    path = File.join(@root, file)
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, text)
    path
  end

  def text_of(file) = File.binread(File.join(@root, file))

  def files = Dir.glob("**/*", File::FNM_DOTMATCH, base: @root).reject { |file| File.directory?(File.join(@root, file)) }.sort

  def test_reads_the_files_each_pattern_matches_in_the_order_of_the_patterns
    keep("sig/a.rbs", "sig")
    keep("lib/b/c.rb", "nested")
    keep("lib/a.rb", "naïve\r\n")
    keep("lib/a.txt", "other")
    FileUtils.mkdir(File.join(@root, "lib", "folder.rb"))

    sources = @project.read("lib/**/*.rb", "sig/**/*.rbs")

    assert_equal %w[lib/a.rb lib/b/c.rb sig/a.rbs], sources.map { |file, _text| file }
    assert_equal "naïve\r\n", sources["lib/a.rb"]
  end

  def test_refuses_a_file_that_is_not_utf_8
    keep("lib/a.rb", "na\xEFve")

    error = assert_raises(Conveyance::Error) { @project.read("lib/*.rb") }

    assert_equal "lib/a.rb: not valid UTF-8", error.message
  end

  def test_refuses_a_link_to_a_file_outside_the_project
    keep("lib/a.rb", "")
    outside = File.join(@folder, "shopkeeper.rb")
    File.write(outside, "secret")
    File.symlink(outside, File.join(@root, "lib", "b.rb"))

    error = assert_raises(Conveyance::Error) { @project.read("lib/*.rb") }

    assert_equal "lib/b.rb: a link to a file outside the project", error.message
  end

  def test_refuses_to_write_through_a_link_out_of_the_project
    outside = File.join(@folder, "outside.rb")
    File.write(outside, "secret")
    FileUtils.mkdir_p(File.join(@root, "lib"))
    File.symlink(outside, File.join(@root, "lib", "b.rb"))

    assert_raises(Conveyance::Error) { @project.write("lib/b.rb" => "x") }
    assert_equal "secret", File.read(outside)
  end

  def test_says_why_it_cannot_read_a_file
    FileUtils.mkdir_p(File.join(@root, "lib"))
    File.symlink("gone.rb", File.join(@root, "lib", "a.rb"))

    error = assert_raises(Conveyance::Error) { @project.read("lib/*.rb") }

    assert_equal "lib/a.rb: #{Errno::ENOENT.new.message}", error.message
  end

  def test_writes_each_file_and_leaves_nothing_else_behind
    keep("lib/a.rb", "old")
    keep("sig/a.rbs", "old")

    @project.write("sig/a.rbs" => "naïve\r\n", "lib/a.rb" => "new\n")

    assert_equal ["new\n".b, "naïve\r\n".b], [text_of("lib/a.rb"), text_of("sig/a.rbs")]
    assert_equal %w[lib/a.rb sig/a.rbs], files
  end

  def test_keeps_the_mode_of_a_file_it_writes
    path = keep("lib/a.rb", "old")
    File.chmod(0o444, path)
    mode = File.stat(path).mode

    @project.write("lib/a.rb" => "new")

    assert_equal ["new", mode], [text_of("lib/a.rb"), File.stat(path).mode]
  end

  def test_writes_through_a_link_inside_the_project
    keep("lib/a.rb", "old")
    File.symlink("a.rb", File.join(@root, "lib", "b.rb"))

    @project.write("lib/b.rb" => "new")

    assert_equal "new", text_of("lib/a.rb")
    assert File.symlink?(File.join(@root, "lib", "b.rb"))
  end

  def test_a_write_that_stops_leaves_the_file_whole_and_the_later_files_alone
    keep("sig/a.rbs", "old")
    keep("lib/a.rb", "old")

    assert_raises(Interrupt) { @project.write("sig/a.rbs" => Interrupted.new, "lib/a.rb" => "new") }
    assert_equal %w[old old], [text_of("sig/a.rbs"), text_of("lib/a.rb")]
    assert_equal %w[lib/a.rb sig/a.rbs], files
  end

  def test_says_why_it_cannot_write_a_file
    error = assert_raises(Conveyance::Error) { @project.write("lib/a.rb" => "new") }

    assert_equal "lib/a.rb: #{Errno::ENOENT.new.message}", error.message
  end

  def test_a_killed_run_leaves_no_file_a_pattern_matches
    path = keep("lib/a.rb", "old")
    beside = Beside.new(File.dirname(path))

    @project.write("lib/a.rb" => beside)

    assert_equal 1, beside.found.size
    assert_match(/\A\./, beside.found.first)
  end

  # Text that looks around as it is written.
  class Beside
    attr_reader :found

    def initialize(folder)
      @folder = folder
    end

    def to_s
      @found = Dir.children(@folder) - ["a.rb"]
      "new"
    end
  end

  # Text that a Ctrl-C interrupts as it is written.
  class Interrupted
    def to_s = raise(Interrupt)
  end
end
