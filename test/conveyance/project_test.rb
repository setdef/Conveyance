# frozen_string_literal: true

require_relative "../test_helper"
require "tmpdir"
require "minitest/mock"

class ProjectTest < Minitest::Test
  def setup
    @folder = Dir.mktmpdir
    @root = File.join(@folder, "shop")
    @project = Conveyance::Project.new(@root, leave: [])
  end

  def teardown = FileUtils.remove_entry(@folder)

  def read(*patterns, folders: []) = @project.read(*patterns, folders:, declaring: [])

  def keep(file, text)
    path = File.join(@root, file)
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, text)
    path
  end

  def text_of(file) = File.binread(File.join(@root, file))

  # A revision to each of `texts` from what `read` has for its file.
  def revisions(texts, read) = texts.map { |file, after| Conveyance::Revision.new(file:, before: read[file], after:) }

  # Writes `texts` over the files as they are now.
  def write(texts)
    read = Conveyance::Sources.new(texts.to_h { |file, _text| [file, (File.file?(File.join(@root, file)) ? text_of(file) : +"").force_encoding(Encoding::UTF_8)] })
    @project.write(revisions(texts, read)) { |file| (@written ||= []) << file }
  end

  def files = Dir.glob("**/*", File::FNM_DOTMATCH, base: @root).reject { |file| File.directory?(File.join(@root, file)) }.sort

  def test_reads_the_files_each_pattern_matches_in_the_order_of_the_patterns
    keep("sig/a.rbs", "sig")
    keep("lib/b/c.rb", "nested")
    keep("lib/a.rb", "naïve\r\n")
    keep("lib/a.txt", "other")
    FileUtils.mkdir(File.join(@root, "lib", "folder.rb"))

    found = read("lib/**/*.rb", "sig/**/*.rbs")

    assert_equal %w[lib/a.rb lib/b/c.rb sig/a.rbs], found.sources.map { |file, _text| file }
    assert_equal "naïve\r\n", found.sources["lib/a.rb"]
  end

  def test_refuses_a_file_that_is_not_utf_8
    keep("lib/a.rb", "na\xEFve")

    found = read("lib/*.rb")

    assert_equal "lib/a.rb: not valid UTF-8. Save it as UTF-8.", unread(found)
    assert_equal ["na\xEFve", ""], [found.unread.fetch(0).text, found.sources["lib/a.rb"]]
  end

  # What is wrong with each file that wasn't read.
  def unread(found) = found.unread.map { |file| file.problem.to_s }.join("\n")

  def test_finds_a_file_that_two_patterns_match_once
    keep("lib/a.rb", "a")

    assert_equal %w[lib/a.rb], Conveyance::Matches.new(root: @root).files(%w[lib/*.rb lib/a.rb]).map(&:file)
  end

  def test_names_a_link_in_folders_that_overlap_once
    outward("lib/shop/vendor")

    assert_equal "lib/shop/vendor: a link to a folder outside the project. Remove the link.", folder_error("lib", "lib/shop")
  end

  def test_a_folder_is_given_as_it_is_spelled
    folder = Conveyance::GivenFolder.new(root: @root, file: "Lib")
    error = assert_raises(Conveyance::FileError) { folder.expect_spelled(["lib"]) }

    assert_equal "Lib: not spelled as the folder is. Write its name as it is on disk.", error.message
    assert_nil folder.expect_spelled(["Lib"])
  end

  def test_refuses_a_link_to_a_file_outside_the_project
    keep("lib/a.rb", "")
    outside = File.join(@folder, "shopkeeper.rb")
    File.write(outside, "secret")
    File.symlink(outside, File.join(@root, "lib", "b.rb"))

    found = read("lib/*.rb")

    assert_equal "lib/b.rb: a link to a file outside the project. Remove the link.", unread(found)
    assert_equal [nil, ""], [found.unread.fetch(0).text, found.sources["lib/b.rb"]]
  end

  def test_refuses_to_write_through_a_link_out_of_the_project
    outside = File.join(@folder, "outside.rb")
    File.write(outside, "secret")
    FileUtils.mkdir_p(File.join(@root, "lib"))
    File.symlink(outside, File.join(@root, "lib", "b.rb"))

    assert_raises(Conveyance::FileError) { write("lib/b.rb" => "x") }
    assert_equal "secret", File.read(outside)
  end

  def test_says_why_it_cannot_read_a_file
    FileUtils.mkdir_p(File.join(@root, "lib"))
    File.symlink("gone.rb", File.join(@root, "lib", "a.rb"))

    assert_equal "lib/a.rb: #{Errno::ENOENT.new.message}. Fix that.", unread(read("lib/*.rb"))
  end

  def test_writes_each_file_and_leaves_nothing_else_behind
    keep("lib/a.rb", "old")
    keep("sig/a.rbs", "old")

    write("sig/a.rbs" => "naïve\r\n", "lib/a.rb" => "new\n")

    assert_equal ["new\n".b, "naïve\r\n".b], [text_of("lib/a.rb"), text_of("sig/a.rbs")]
    assert_equal %w[lib/a.rb sig/a.rbs], files
  end

  def test_names_every_file_it_cannot_read
    keep("lib/a.rb", "na\xEFve")
    keep("lib/b.rb", "na\xEFve")

    keep("lib/c.rb", "c")

    found = read("lib/*.rb")

    assert_equal ["lib/a.rb", "lib/b.rb"], found.unread.map(&:file)
    assert_equal "c", found.sources["lib/c.rb"]
  end

  def test_writes_no_file_when_one_changed_after_it_was_read
    keep("sig/a.rbs", "old")
    keep("lib/a.rb", "old")
    read = read("sig/*.rbs", "lib/*.rb").sources
    keep("lib/a.rb", "saved by an editor")

    error = assert_raises(Conveyance::FileError) { @project.write(revisions({ "sig/a.rbs" => "new", "lib/a.rb" => "new" }, read)) }

    assert_equal ["old", "saved by an editor"], [text_of("sig/a.rbs"), text_of("lib/a.rb")]
    assert_equal "lib/a.rb: changed after Conveyance read it. Check the change.", error.message
  end

  def test_keeps_a_change_saved_while_it_wrote_the_files_before
    keep("sig/a.rbs", "old")
    keep("lib/a.rb", "old")
    read = read("sig/*.rbs", "lib/*.rb").sources

    error = assert_raises(Conveyance::FileError) do
      @project.write(revisions({ "sig/a.rbs" => "new", "lib/a.rb" => "new" }, read)) { keep("lib/a.rb", "saved by an editor") }
    end

    assert_equal ["new", "saved by an editor"], [text_of("sig/a.rbs"), text_of("lib/a.rb")]
    assert_equal ["lib/a.rb"], error.problems.map { |problem| problem.spot.to_s }
    assert_equal %w[lib/a.rb sig/a.rbs], files
  end

  def test_keeps_the_mode_of_a_file_it_writes
    path = keep("lib/a.rb", "old")
    File.chmod(0o444, path)
    mode = File.stat(path).mode

    write("lib/a.rb" => "new")

    assert_equal ["new", mode], [text_of("lib/a.rb"), File.stat(path).mode]
  end

  # Refuses a new file in the folders named `names`, as a folder without write
  # permission does.
  def refusing_drafts_in(*names, &)
    make = Dir.method(:mktmpdir)
    refusing = -> (prefix, folder) { names.include?(File.basename(folder)) ? raise(Errno::EACCES, folder) : make.call(prefix, folder) }
    Dir.stub(:mktmpdir, refusing, &)
  end

  def test_a_file_it_cannot_write_stops_it_before_it_writes_any
    keep("sig/a.rbs", "old")
    keep("lib/a.rb", "old")

    error = refusing_drafts_in("lib") { assert_raises(Conveyance::FileError) { write("sig/a.rbs" => "new", "lib/a.rb" => "new") } }

    assert_equal "lib/a.rb: #{Errno::EACCES.new.message}. Fix that.", error.message
    assert_equal %w[old old], [text_of("sig/a.rbs"), text_of("lib/a.rb")]
    assert_equal %w[lib/a.rb sig/a.rbs], files
    assert_nil @written
  end

  def test_names_every_file_it_cannot_write
    keep("sig/a.rbs", "old")
    keep("lib/a.rb", "old")

    error = refusing_drafts_in("lib", "sig") { assert_raises(Conveyance::FileError) { write("sig/a.rbs" => "new", "lib/a.rb" => "new") } }

    assert_equal ["sig/a.rbs", "lib/a.rb"], error.problems.map { |problem| problem.spot.to_s }
  end

  def test_writes_through_a_link_inside_the_project
    keep("lib/a.rb", "old")
    File.symlink("a.rb", File.join(@root, "lib", "b.rb"))

    write("lib/b.rb" => "new")

    assert_equal "new", text_of("lib/a.rb")
    assert File.symlink?(File.join(@root, "lib", "b.rb"))
  end

  def test_a_write_that_stops_leaves_the_file_whole_and_the_later_files_alone
    keep("sig/a.rbs", "old")
    keep("lib/a.rb", "old")

    assert_raises(Interrupt) { write("sig/a.rbs" => Interrupted.new, "lib/a.rb" => "new") }
    assert_equal %w[old old], [text_of("sig/a.rbs"), text_of("lib/a.rb")]
    assert_equal %w[lib/a.rb sig/a.rbs], files
  end

  def test_says_why_it_cannot_write_a_file
    error = assert_raises(Conveyance::FileError) { write("lib/a.rb" => "new") }

    assert_equal "lib/a.rb: #{Errno::ENOENT.new.message}. Fix that.", error.message
  end

  def test_a_killed_run_leaves_no_file_a_pattern_matches
    path = keep("lib/a.rb", "old")
    beside = Beside.new(File.dirname(path))

    write("lib/a.rb" => beside)

    assert_equal 1, beside.found.size
    assert_match(/\A\./, beside.found.first)
  end

  def folder_error(*folders) = unread(read("lib/**/*.rb", folders:))

  def outward(link)
    FileUtils.mkdir_p([File.dirname(File.join(@root, link)), File.join(@folder, "elsewhere")])
    File.symlink(File.join(@folder, "elsewhere"), File.join(@root, link))
  end

  def test_refuses_a_link_to_a_folder_outside_the_project
    outward("lib/shop/vendor")

    assert_equal "lib/shop/vendor: a link to a folder outside the project. Remove the link.", folder_error("lib")
  end

  def test_names_a_link_that_a_pattern_matches_once
    outward("lib/vendor.rb")

    assert_equal 1, folder_error("lib").lines.size
  end

  def test_refuses_a_folder_that_is_itself_a_link_out_of_the_project
    outward("lib")

    error = assert_raises(Conveyance::FileError) { read("lib/**/*.rb", folders: ["lib"]) }

    assert_equal "lib: a link to a folder outside the project. Remove the link.", error.message
  end

  def test_reads_past_links_that_stay_in_the_project_and_what_no_pattern_matches
    keep("lib/a.rb", "a")
    File.symlink("..", File.join(@root, "lib", "root"))
    File.symlink("gone", File.join(@root, "lib", "dangling"))
    outward("lib/.hidden")

    assert_equal(["lib/a.rb"], read("lib/**/*.rb", folders: ["lib"]).sources.map { |file, _text| file })
  end

  def test_names_every_folder_it_cannot_list
    keep("lib/a/b.rb", "")
    keep("lib/c/d.rb", "")
    list = Dir.method(:children)
    refusing = -> (path) { path.end_with?("/a", "/c") ? raise(Errno::EACCES, path) : list.call(path) }

    message = Dir.stub(:children, refusing) { folder_error("lib") }

    why = "#{Errno::EACCES.new.message}. Fix that."
    assert_equal ["lib/a: #{why}", "lib/c: #{why}"], message.lines(chomp: true).sort
  end

  def test_a_folder_that_it_cannot_read_is_no_empty_file
    outward("lib/shop")

    assert_empty read("lib/**/*.rb", folders: ["lib"]).sources.to_a
  end

  def test_a_glimpse_of_a_file_stops_nothing
    FileUtils.mkdir_p(File.join(@root, "lib"))
    File.binwrite(File.join(@root, "lib/latin.rb"), "caf\xE9\r\nb\r\n")

    assert_equal ["caf\uFFFD\nb\n", ""], %w[lib/latin.rb lib/gone.rb].map { |file| Conveyance::ProjectFile.new(root: @root, file:).glimpse }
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
