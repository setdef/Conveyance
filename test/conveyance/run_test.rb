# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../made_up_language"
require "stringio"
require "delegate"
require "tmpdir"
require "minitest/mock"

class RunTest < Minitest::Test
  LAYOUT = Conveyance::Layout.new(folders: %w[lib sig], patterns: %w[lib/**/*.txt sig/**/*.txt], given: {}, declaring: [])

  SETTINGS = ".config/conveyance/config.kdl"

  UNSAID = "conveyance: this project hasn't said what to move. Run conveyance init, or give it after the command: rdoc --as=markdown, jsdoc, or doxygen\n"

  # A kind of comment that takes the settings' forms, and "plain". It keeps those
  # that a run asked for.
  class Kind < Data.define(:made, :asked)
    def initialize(made:, asked: []) = super

    def label = "rdoc"

    def layout = LAYOUT

    def example = "move { rdoc as=markdown }"

    def question = "Move the comments in .txt files?"

    def forms = %w[markdown written]

    def language(form, _root, _folders = nil)
      asked << form
      made
    end
  end

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "shop")
    keep("lib/a.txt", "pay: Takes it.\n")
    keep("sig/a.txt", "pay\n")
  end

  def teardown = FileUtils.remove_entry(@folder)

  def keep(file, text)
    path = File.join(@root, file)
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, text)
  end

  def texts = %w[lib/a.txt sig/a.txt].map { |file| File.binread(File.join(@root, file)) }

  # The status and both streams of a run.
  def run_in(current = @root, action = "move", language: MadeUpLanguage.new, **)
    out = StringIO.new
    err = StringIO.new
    console = Conveyance::Console.new(out:, err:)
    @kind = Kind.new(language)
    session = Conveyance::Session.new(console:, kinds: Conveyance::Kinds.new(all: [@kind]), current:, prompt: nil)
    status = request(action, **).answer(session)
    [status, out.string, err.string]
  end

  def request(action = "move", kinds: ["rdoc"], form: "plain", folder: ".", paths: [], quiet: false)
    Conveyance::Run.new(action:, move: Conveyance::CommandText.new(kinds:, forms: { "rdoc" => form }.compact, folder:, paths:), quiet:)
  end

  # A run whose command line leaves both out.
  def run_by_settings(current = @root, action = "move", kinds: [], form: nil, **) = run_in(current, action, kinds:, form:, **)

  def said(text) = "conveyance: #{text}\n"

  # What the settings of a documentation tool leave out.
  LeftOut = Data.define(:files) do
    def include?(file) = files.include?(file)

    def omission(selection) = Conveyance::Omission.new(settings: "docs/settings", files: files.select { |file| selection.include?(file) })
  end

  # A layout that has such settings.
  class Narrow < SimpleDelegator
    def narrow(project) = project.without([LeftOut.new(files: %w[lib/b.txt])])
  end

  def test_says_in_front_of_the_last_line_what_is_left_out
    keep("lib/b.txt", "refund: Gives it back.\n!Broken.\n")
    language = MadeUpLanguage.new(layout: Narrow.new(LAYOUT))
    left = "1 file with a doc comment stays as it is, since it's left out in docs/settings"
    move = "lib/a.txt:1: pay -> sig/a.txt:1\n"

    assert_equal [1, move, said(left) + said("1 doc comment would move")], run_in(@root, "check", language:)
    assert_equal [1, move, ""], run_in(@root, "check", language:, quiet: true)
    assert_equal [0, move, said(left) + said("moved 1 doc comment")], run_in(language:)
    assert_equal [0, "", said(left) + said("every other doc comment is on its declaration")], run_in(language:)
    assert_equal [0, "", said("every doc comment that --only names is on its declaration")], run_in(language:, paths: ["lib/a.txt"])
  end

  def test_moves_each_comment_and_lists_the_moves
    assert_equal [0, "lib/a.txt:1: pay -> sig/a.txt:1\n", said("moved 1 doc comment")], run_in
    assert_equal ["", "pay: Takes it.\n"], texts
    assert_equal ["plain"], @kind.asked
    assert_equal [0, "", said("every doc comment is on its declaration")], run_in
  end

  def keep_two
    keep("lib/b.txt", "refund: Gives it back.\n")
    keep("sig/b.txt", "refund\n")
  end

  def test_moves_only_the_comments_that_only_names
    keep_two

    assert_equal [0, "lib/b.txt:1: refund -> sig/b.txt:1\n", said("moved 1 doc comment")], run_in(paths: ["sig/b.txt"])
    assert_equal ["pay: Takes it.\n", "pay\n"], texts
    assert_equal [0, "", said("every doc comment that --only names is on its declaration")], run_in(paths: ["sig/b.txt"])
  end

  def test_counts_only_the_comments_that_a_check_of_some_files_names
    keep_two

    assert_equal [1, "lib/b.txt:1: refund -> sig/b.txt:1\n", said("1 doc comment would move")], run_in(@root, "check", paths: ["lib/b.txt"])
  end

  def test_takes_the_paths_of_only_from_the_current_folder
    assert_equal [1, "shop/lib/a.txt:1: pay -> shop/sig/a.txt:1\n", said("1 doc comment would move")], run_in(@folder, "check", folder: "shop", paths: ["shop/lib"])
  end

  def test_a_path_that_is_not_there_stops_a_check_before_it_reads_the_project
    keep("lib/a.txt", "\xFF")

    status, out, err = run_in(@root, "check", paths: ["lib/gone.txt"])

    assert_equal [2, ""], [status, out]
    assert_match(%r{\Aconveyance: --only can't find lib/gone.txt: .+\n\z}, err)
  end

  # What standard error has by the time the project is first read.
  class Watched < SimpleDelegator
    attr_reader :said_before_reading

    def initialize(err)
      super(MadeUpLanguage.new)
      @err = err
    end

    # The layout is what a run asks for first, to find the files.
    def layout
      @said_before_reading ||= @err.string.dup
      super
    end
  end

  def test_says_each_step_on_a_terminal_from_before_it_reads_the_project
    err = StringIO.new
    err.define_singleton_method(:tty?) { true }
    language = Watched.new(err)
    session = Conveyance::Session.new(console: Conveyance::Console.new(out: StringIO.new, err:), kinds: Conveyance::Kinds.new(all: [Kind.new(language)]), current: @root, prompt: nil)

    request.answer(session)

    assert_equal said("reading the project"), language.said_before_reading
    assert_equal %w[reading working writing].zip(["the project", "out the moves", "the files"]).map { |verb, rest| said("#{verb} #{rest}") }.join + said("moved 1 doc comment"), err.string
  end

  def test_a_check_lists_the_moves_and_writes_nothing
    before = texts

    assert_equal [1, "lib/a.txt:1: pay -> sig/a.txt:1\n", said("1 doc comment would move")], run_in(@root, "check")
    assert_equal before, texts
  end

  def test_a_dry_run_lists_the_moves_and_succeeds
    before = texts

    assert_equal [0, "lib/a.txt:1: pay -> sig/a.txt:1\n", said("1 doc comment would move")], run_in(@root, "dry-run")
    assert_equal [0, "lib/a.txt:1: pay -> sig/a.txt:1\n", ""], run_in(@root, "dry-run", quiet: true)
    assert_equal before, texts
  end

  def test_says_where_readers_find_what_was_hidden_from_them
    keep("lib/a.txt", "pay,refund: [Ask.]\nvoid: [Then.]\nopen: Opens.\n")
    keep("sig/a.txt", "pay\nrefund\nvoid\nopen\n")
    revealed = said("Readers see 2 doc comments whole")

    assert_equal said("3 doc comments would move").prepend(revealed), run_in(@root, "check")[2]
    assert_equal [0, "", revealed], run_in(quiet: true)
    assert_equal [0, "", ""], run_in(quiet: true)
  end

  def test_moves_what_the_settings_list_as_they_say
    keep(SETTINGS, "move { rdoc as=written }")

    assert_equal [1, "lib/a.txt:1: pay -> sig/a.txt:1\n", said("1 doc comment would move")], run_by_settings(@root, "check")
    assert_equal [1, said("1 doc comment would move")], run_by_settings(@folder, "check", kinds: ["rdoc"], folder: "shop").values_at(0, 2)
    assert_equal ["written"], @kind.asked
    assert_equal [0, "lib/a.txt:1: pay -> sig/a.txt:1\n", said("moved 1 doc comment")], run_by_settings
    assert_equal ["", "pay: Takes it.\n"], texts
    assert_equal ["written"], @kind.asked
  end

  # A second kind of comment, whose projects have a folder named src, and files that end
  # in .web.
  class Other < Data.define(:made)
    LAYOUT = Conveyance::Layout.new(folders: %w[src], patterns: %w[lib/**/*.web sig/**/*.web], given: {}, declaring: [])

    def label = "jsdoc"

    def layout = LAYOUT

    def example = "move { jsdoc }"

    def question = "Move the comments in .web files?"

    def forms = []

    def language(_form, root, _folders = nil) = root.path.end_with?("shop") && made
  end

  # What a run says, and its status, in a project that can have either kind.
  def run_of_two(current = @root, **)
    err = StringIO.new
    kinds = Conveyance::Kinds.new(all: [Kind.new(MadeUpLanguage.new), Other.new(MadeUpLanguage.new(layout: Other::LAYOUT))])
    [request("check", **).answer(Conveyance::Session.new(console: Conveyance::Console.new(out: StringIO.new, err:), kinds:, current:, prompt: nil)), err.string]
  end

  def test_a_run_is_about_the_kind_that_the_command_line_gives
    keep("src/a.txt", "")

    assert_equal [1, said("1 doc comment would move")], run_of_two
    assert_equal [0, said("every doc comment is on its declaration")], run_of_two(kinds: ["jsdoc"])
  end

  def test_says_what_the_root_of_a_project_has_for_the_kinds_that_the_run_can_be_about
    refusal = "the current folder isn't a project's root, which has .config/conveyance/config.kdl, or"
    advice = "Go to the root, or give it with -C"

    assert_equal said("#{refusal} src/. #{advice}"), run_of_two(@folder, kinds: ["jsdoc"])[1]
    assert_equal said("#{refusal} lib/ and sig/, or src/. #{advice}"), run_of_two(@folder, kinds: [])[1]
    assert_includes run_of_two(kinds: [])[1], "this project hasn't said what to move."
  end

  def test_there_is_no_other_kind
    assert_equal "no kind yard", assert_raises(KeyError) { run_of_two(kinds: ["yard"]) }.message
  end

  def test_the_command_line_counts_in_place_of_the_settings
    keep(SETTINGS, "move { rdoc as=written }")

    assert_equal said("1 doc comment would move"), run_by_settings(@root, "check", kinds: ["rdoc"], form: "markdown")[2]
    assert_equal ["markdown"], @kind.asked
  end

  def test_a_mistake_in_the_settings_stops_every_run_before_the_project_is_read
    keep(SETTINGS, "move { rdoc as=html }")
    keep("lib/a.txt", "na\xEFve")
    wrong = "config.kdl: rdoc can't have as=html, only as=markdown or as=written, from, or to."

    assert_equal [2, "", said(".config/conveyance/#{wrong}")], run_by_settings
    assert_equal [2, "", said("shop/.config/conveyance/#{wrong}")], run_in(@folder, "check", folder: "shop", quiet: true)
  end

  def test_settings_that_list_nothing_move_nothing
    keep(SETTINGS, "")

    assert_equal [2, "", UNSAID], run_by_settings
    assert_equal [2, "", said(".config/conveyance/config.kdl: nothing in it says to move rdoc, such as move { rdoc as=markdown }.")], run_by_settings(kinds: ["rdoc"], form: "markdown")
  end

  def test_a_folder_with_settings_is_a_root_whatever_it_lacks
    keep(SETTINGS, "move { rdoc as=markdown }")
    FileUtils.remove_entry(File.join(@root, "sig"))

    assert_equal "sig: #{Errno::ENOENT.new.message}. Fix that.\n#{said('changed no file: 1 problem, and this version moves doc comments only once every problem is solved')}", run_by_settings[2]
  end

  def test_asks_for_what_neither_the_settings_nor_the_command_line_say
    assert_equal [2, "", UNSAID], run_by_settings
    run_by_settings(kinds: ["rdoc"])

    assert_equal [nil], @kind.asked
  end

  def test_reads_the_settings_of_no_folder_but_the_root
    keep(SETTINGS, "move { rdoc as=markdown }")

    assert_equal 2, run_by_settings(File.join(@root, "lib"))[0]
  end

  def test_refuses_settings_that_it_cannot_read
    keep(SETTINGS, "na\xEFve")

    assert_equal said("#{SETTINGS}: not valid UTF-8. Save it as UTF-8."), run_by_settings[2]
  end

  def test_refuses_a_link_in_place_of_settings_that_leads_out_or_nowhere
    path = File.join(@root, SETTINGS)
    FileUtils.mkdir_p(File.dirname(path))
    File.symlink("gone.kdl", path)

    assert_equal said("#{SETTINGS}: #{Errno::ENOENT.new.message}. Fix that."), run_in[2]
    File.write(File.join(@folder, "gone.kdl"), "")
    File.unlink(path)
    File.symlink(File.join(@folder, "gone.kdl"), path)

    assert_equal said("#{SETTINGS}: a link to a file outside the project. Remove the link."), run_in[2]
  end

  def test_says_when_the_system_does_not_let_it_look_for_settings
    File.stub(:lstat, -> (path) { raise(Errno::EACCES, path) }) do
      assert_equal said("#{SETTINGS}: #{Errno::EACCES.new.message}. Fix that."), run_in[2]
    end
  end

  def test_a_file_in_place_of_the_settings_folder_is_no_settings
    keep(".config", "")

    assert_equal 0, run_in[0]
    assert_equal false, Conveyance::SettingsFile.in(@root).exist?
  end

  def test_a_check_of_a_moved_project_passes
    run_in

    assert_equal [0, "", said("every doc comment is on its declaration")], run_in(@root, "check")
  end

  def test_a_quiet_run_prints_nothing_and_a_quiet_check_lists_the_moves
    assert_equal [1, "lib/a.txt:1: pay -> sig/a.txt:1\n", ""], run_in(@root, "check", quiet: true)
    assert_equal [0, "", ""], run_in(quiet: true)
    assert_equal [0, "", ""], run_in(@root, "check", quiet: true)
  end

  def test_starts_each_path_from_the_current_folder
    assert_equal [1, "shop/lib/a.txt:1: pay -> shop/sig/a.txt:1\n", said("1 doc comment would move")], run_in(@folder, "check", folder: "shop")
  end

  def test_lists_the_moves_by_the_comments_place
    keep("lib/b.txt", "refund: Gives it back.\n")
    keep("lib/a.txt", "other,pay: Takes it.\n")
    keep("sig/a.txt", "refund\npay\nother\n")

    _status, moves, summary = run_in(@root, "check")

    assert_equal "lib/a.txt:1: other -> sig/a.txt:3\nlib/a.txt:1: pay -> sig/a.txt:2\nlib/b.txt:1: refund -> sig/a.txt:1\n", moves
    assert_equal said("2 doc comments would move"), summary
  end

  def test_a_problem_lists_no_move_and_changes_no_file
    keep("lib/a.txt", "pay: Takes it.\nrefund: Gives it back.\n")
    before = texts
    problem = "shop/lib/a.txt:2: refund has no declaration. Declare it in shop/sig/a.txt.\n"

    assert_equal [2, "", problem + said("changed no file: 1 of 2 doc comments can't move, and this version moves the others only once it can")], run_in(@folder, "check", folder: "shop")
    assert_equal [2, "", problem], run_in(@folder, folder: "shop", quiet: true)
    assert_equal before, texts
  end

  def test_says_that_it_moves_the_others_only_once_those_that_cannot_move_can
    keep("lib/a.txt", "pay: Takes it.\nrefund: Gives it back.\nvoid: Cancels.\n")
    keep("sig/a.txt", "pay\nrefund\n")
    one = said("changed no file: 1 of 3 doc comments can't move, and this version moves the others only once it can")

    %w[move dry-run check].each { |action| assert_equal one, run_in(@root, action)[2].lines.last }
    keep("sig/a.txt", "pay\n")

    assert_equal said("changed no file: 2 of 3 doc comments can't move, and this version moves the others only once they can"), run_in[2].lines.last
  end

  def test_says_only_how_many_cannot_move_when_none_of_them_can
    keep("lib/a.txt", "void: Cancels.\nopen: Opens.\n")

    assert_equal said("changed no file: 2 of 2 doc comments can't move"), run_in[2].lines.last
  end

  def test_counts_each_comment_it_cannot_place_once
    keep("lib/a.txt", "refund,void: Gives it back.\n")

    assert_includes run_in[2], said("changed no file: 1 of 1 doc comment can't move")
  end

  def test_counts_problems_when_none_is_about_a_comment
    keep("lib/a.txt", "pay: Takes it.\n!Broken.\n")

    assert_includes run_in[2], said("changed no file: 1 problem, and this version moves doc comments only once every problem is solved")
  end

  def test_names_every_file_it_cannot_read
    keep("lib/a.txt", "na\xEFve")
    keep("sig/a.txt", "na\xEFve")
    wrong = ": not valid UTF-8. Save it as UTF-8.\n"

    assert_equal [2, "", "lib/a.txt#{wrong}sig/a.txt#{wrong}#{said('changed no file: 2 problems, and this version moves doc comments only once every problem is solved')}"], run_in
  end

  def test_a_file_saved_during_the_run_stops_it_before_any_write
    status, moves, error = run_in(language: Saving.new(File.join(@root, "lib/a.txt")))

    assert_equal [2, ""], [status, moves]
    assert_includes error, "lib/a.txt: changed after Conveyance read it."
    assert_includes error, said("changed no file: 1 problem")
    assert_equal ["saved\n", "pay\n"], texts
  end

  def test_a_run_that_stops_while_writing_lists_the_moves_it_made
    two_files
    full = DiskFull.new(@root, leave: [])

    Conveyance::Project.stub(:new, full) do
      assert_equal [2, "lib/a.txt:1: pay -> sig/a.txt:1\n", "lib/b.txt: No space left on device.\n#{said('stopped with 1 doc comment moved. Running the same command again finishes the move')}"], run_in
    end
  end

  def test_a_quiet_run_that_stops_says_only_why
    two_files
    full = DiskFull.new(@root, leave: [])

    Conveyance::Project.stub(:new, full) do
      assert_equal [2, "", "lib/b.txt: No space left on device.\n"], run_in(quiet: true)
    end
  end

  def test_a_signal_while_writing_lists_the_moves_made_and_says_the_move_is_unfinished
    two_files
    stopped = Stopped.new(@root, leave: [])
    out = StringIO.new

    Conveyance::Project.stub(:new, stopped) do
      signal = assert_raises(Conveyance::Unfinished) { run_on(out) }
      assert_equal Signal.list["INT"], signal.signo
    end
    assert_equal "lib/a.txt:1: pay -> sig/a.txt:1\n", out.string
  end

  def run_on(out)
    console = Conveyance::Console.new(out:, err: StringIO.new)
    session = Conveyance::Session.new(console:, kinds: Conveyance::Kinds.new(all: [Kind.new(MadeUpLanguage.new)]), current: @root, prompt: nil)
    request.answer(session)
  end

  def two_files
    keep("lib/b.txt", "refund: Gives it back.\n")
    keep("sig/a.txt", "pay\nrefund\n")
  end

  def test_refuses_a_folder_that_is_not_a_root_and_looks_for_no_other
    refusal = "isn't a project's root, which has .config/conveyance/config.kdl, or lib/ and sig/. Go to the root, or give it with -C"

    assert_equal [2, "", said("the current folder #{refusal}")], run_in(File.join(@root, "lib"))
    assert_equal [2, "", said("lib #{refusal}")], run_in(folder: "lib")
  end

  def test_a_folder_with_only_one_of_the_folders_is_not_a_root
    FileUtils.remove_entry(File.join(@root, "sig"))

    assert_equal said("the current folder isn't a project's root, which has .config/conveyance/config.kdl, or lib/ and sig/. Go to the root, or give it with -C"), run_in[2]
  end

  def test_refuses_a_folder_that_does_not_exist
    assert_equal [2, "", said("there is no folder gone")], run_in(folder: "gone")
  end

  def test_gives_the_whole_path_when_none_leads_from_the_current_folder
    folder = Conveyance::ProjectFolder.new(path: @root, given: ".")

    assert_equal @root, folder.path_from("elsewhere")
  end

  def test_a_link_to_a_folder_outside_the_project_stops_the_run
    File.symlink(@folder, File.join(@root, "lib", "outside"))
    refusal = "lib/outside: a link to a folder outside the project. Remove the link.\n"

    assert_equal [2, "", refusal + said("changed no file: 1 problem, and this version moves doc comments only once every problem is solved")], run_in(@root, "check")
  end

  def test_follows_a_link_before_the_two_dots_after_it
    other = File.join(@folder, "other")
    FileUtils.mkdir_p([File.join(other, "lib"), File.join(other, "sig")])
    File.symlink(File.join(other, "lib"), File.join(@root, "link"))
    before = texts

    assert_equal [0, "", said("every doc comment is on its declaration")], run_in(folder: "link/..")
    assert_equal before, texts
  end

  def test_takes_a_tilde_as_a_folders_name
    assert_equal [2, "", said("there is no folder ~")], run_in(folder: "~")
  end

  def test_takes_an_absolute_folder_from_anywhere
    assert_equal 1, run_in(@folder, "check", folder: @root).first
    assert_equal [2, "", said("there is no folder #{@root}/gone")], run_in(@folder, folder: "#{@root}/gone")
  end

  def test_a_folder_it_cannot_follow_keeps_the_path_it_was_given
    session = Conveyance::Session.new(console: nil, kinds: Conveyance::Kinds.new(all: []), current: @root, prompt: nil)
    gone = File.join(@folder, "gone")

    assert_equal [gone, File.join(@root, "gone")], [session.project_folder(gone).path, session.project_folder("gone").path]
  end

  # A project whose disk fills before its last file is written.
  class DiskFull < Conveyance::Project
    def write(revisions)
      super(revisions.reject { |revision| revision.file == "lib/b.txt" }) { |file| yield file }
      raise Conveyance::FileError.new([Conveyance::FileProblem.new(spot: Conveyance::Path.new(file: "lib/b.txt"), message: "No space left on device.")])
    end
  end

  # A project that a Ctrl-C stops before its last file is written.
  class Stopped < Conveyance::Project
    def write(revisions)
      super(revisions.reject { |revision| revision.file == "lib/b.txt" }) { |file| yield file }
      raise Interrupt
    end
  end

  # A language during whose reading an editor saves a file.
  class Saving < MadeUpLanguage
    def initialize(path, **)
      super(**)
      @path = path
    end

    def render(sources)
      File.binwrite(@path, "saved\n")
      super
    end
  end
end
