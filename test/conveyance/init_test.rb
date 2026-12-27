# frozen_string_literal: true

require_relative "run_test"

class InitTest < Minitest::Test
  SETTINGS = RunTest::SETTINGS

  WRITTEN = "move { rdoc as=markdown }"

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

  def settings = File.binread(File.join(@root, SETTINGS))

  # Every name below the folder, the drafts' dot names among them.
  def names = Dir.glob("**/*", File::FNM_DOTMATCH, base: @folder).sort

  # Answers each question with the next of its words, and remembers what it was
  # asked.
  class Person
    attr_reader :asked

    def initialize(*words)
      @words = words
      @asked = []
    end

    def ask(question)
      asked << question.text
      question.answers[@words.shift]
    end
  end

  # The status and both streams of the answer to a request in the folder
  # `current`.
  def answer(request, current = @root, prompt: Conveyance::NoPrompt.new)
    out = StringIO.new
    err = StringIO.new
    console = Conveyance::Console.new(out:, err:)
    session = Conveyance::Session.new(console:, kinds: Conveyance::Kinds.new(all: [RunTest::Kind.new(MadeUpLanguage.new), RunTest::Other.new(MadeUpLanguage.new(layout: RunTest::Other::LAYOUT))]), current:, prompt:)
    status = request.answer(session)
    [status, out.string, err.string]
  end

  def init(current = @root, kinds: ["rdoc"], form: "markdown", folder: ".", quiet: false, asks: true, **)
    answer(Conveyance::Init.new(command: Conveyance::CommandText.new(kinds:, forms: { "rdoc" => form }.compact, folder:, paths: []), quiet:, asks:), current, **)
  end

  # A run of `init` in which a person answers with `words`, and whose command
  # line says nothing about the move unless `kinds` does.
  def ask(*words, kinds: [], **)
    @person = Person.new(*words)
    init(kinds:, form: nil, prompt: @person, **)
  end

  def move
    command = Conveyance::CommandText.new(kinds: [], forms: {}, folder: ".", paths: [])
    answer(Conveyance::Run.new(action: "move", move: command, quiet: true))
  end

  def said(text) = "conveyance: #{text}\n"

  def assert_refused(message, **)
    before = names

    assert_equal [2, "", said(message)], init(**)
    assert_equal before, names
  end

  def test_writes_the_settings_file_and_prints_what_it_wrote
    assert_equal [0, "", "#{said("wrote #{SETTINGS}:")}#{WRITTEN}\n"], init
    assert_equal "#{WRITTEN}\n", settings
    assert_equal %w[shop shop/.config shop/.config/conveyance shop/.config/conveyance/config.kdl shop/lib shop/lib/a.txt shop/sig shop/sig/a.txt], names - ["."]
  end

  def test_a_move_then_needs_nothing_on_the_command_line
    init

    assert_equal [0, "", ""], move
    assert_equal "pay: Takes it.\n", File.binread(File.join(@root, "sig/a.txt"))
  end

  def test_writes_the_form_that_it_is_given
    init(form: "written")

    assert_equal "move { rdoc as=written }\n", settings
  end

  def test_writes_a_kind_without_forms
    keep("src/a.txt", "")

    assert_equal [0, "", "#{said("wrote #{SETTINGS}:")}move { jsdoc }\n"], init(kinds: ["jsdoc"], form: nil)
    assert_equal({ "jsdoc" => nil }, Conveyance::Settings.parse(settings).listed.transform_values(&:form))
  end

  BOTH = "move {\n    rdoc as=markdown\n    jsdoc\n}\n"

  def test_writes_both_kinds
    keep("src/a.txt", "")

    assert_equal [0, "", "#{said("wrote #{SETTINGS}:")}#{BOTH}"], init(kinds: %w[jsdoc rdoc])
    assert_equal BOTH, settings
    assert_equal({ "rdoc" => "markdown", "jsdoc" => nil }, Conveyance::Settings.parse(settings).listed.transform_values(&:form))
  end

  def test_writes_no_kind_that_the_folder_is_not_a_root_for
    assert_refused "the current folder isn't a project's root, which has #{SETTINGS}, or src/. Go to the root, or give it with -C", kinds: %w[rdoc jsdoc]
  end

  def test_asks_how_the_one_with_forms_moves_when_the_command_line_gives_both
    keep("src/a.txt", "")

    assert_equal 0, ask("markdown", kinds: %w[rdoc jsdoc]).first
    assert_equal [BOTH, 1], [settings, @person.asked.size]
  end

  def test_says_how_to_give_the_form_when_the_command_line_has_both
    keep("src/a.txt", "")

    assert_refused "wrote no settings file. Say what moves and how: conveyance init rdoc jsdoc --as rdoc=markdown, for pages that RDoc builds, or with --as rdoc=written, for pages that YARD builds", kinds: %w[rdoc jsdoc], form: nil
  end

  def test_writes_in_the_folder_it_is_given_and_shows_the_path_to_it
    assert_equal said("wrote shop/#{SETTINGS}:") + "#{WRITTEN}\n", init(@folder, folder: "shop")[2]
    assert_equal "#{WRITTEN}\n", settings
  end

  def test_says_nothing_when_quiet
    assert_equal [0, "", ""], init(quiet: true)
    assert_equal "#{WRITTEN}\n", settings
  end

  def test_keeps_the_folders_that_are_there
    keep(".config/conveyance/other", "")

    assert_equal 0, init.first
    assert_equal "#{WRITTEN}\n", settings
  end

  def test_never_changes_a_file_that_is_there
    keep(SETTINGS, "// Ours")

    assert_refused "#{SETTINGS}: there already, and Conveyance doesn't change it."
    assert_refused "#{SETTINGS}: there already, and Conveyance doesn't change it.", form: nil
    assert_equal "// Ours", settings
  end

  def test_a_link_that_leads_nowhere_is_a_file_that_is_there
    FileUtils.mkdir_p(File.join(@root, ".config/conveyance"))
    File.symlink("gone.kdl", File.join(@root, SETTINGS))

    assert_refused "#{SETTINGS}: there already, and Conveyance doesn't change it."
  end

  def test_looks_again_before_it_puts_the_file_in_place
    keep(SETTINGS, "// Saved meanwhile")
    file = Conveyance::NewFile.new(root: @root, file: SETTINGS)

    error = assert_raises(Conveyance::FileError) { file.create("#{WRITTEN}\n") }
    assert_equal "#{SETTINGS}: there already, and Conveyance doesn't change it.", error.message
    assert_equal "// Saved meanwhile", settings
    assert_equal ["config.kdl"], Dir.children(File.join(@root, ".config/conveyance"))
  end

  def test_says_what_to_type_when_the_command_line_leaves_the_form_open
    message = "wrote no settings file. Say what moves and how: conveyance init rdoc --as=markdown, for pages that RDoc builds, or with --as=written, for pages that YARD builds"

    assert_refused message, form: nil
    assert_refused "#{message}. For JSDoc comments: conveyance init jsdoc. For Doxygen comments: conveyance init doxygen. For several, such as RDoc and JSDoc: conveyance init rdoc jsdoc --as rdoc=markdown", kinds: [], form: nil
  end

  def test_the_command_that_it_says_to_type_has_the_folder
    assert_includes init(@folder, kinds: [], form: nil, folder: "shop")[2], ": conveyance init rdoc --as=markdown -C shop, for pages"
  end

  def test_asks_what_the_command_line_leaves_open
    assert_equal 0, ask("y", "written").first
    assert_equal "move { rdoc as=written }\n", settings
    assert_equal ["Move the comments in .txt files? [y/n]", <<~QUESTION.chomp], @person.asked
      RDoc hides what is between #-- and #++ in lib/, and not in sig/. Moved as written, that text is on RDoc's pages. Moved as markdown, it is in a page's source, and ri prints it.
      As markdown, for pages that RDoc builds, or as written, for pages that YARD builds?
    QUESTION
  end

  def test_takes_yes_and_no_in_full
    assert_equal [2, 0], [ask("no", "written").first, ask("yes", "written").first]
  end

  def test_asks_only_how_when_the_command_line_gives_the_kind
    assert_equal 0, ask("markdown", kinds: ["rdoc"]).first
    assert_equal 1, @person.asked.size
    assert_equal "#{WRITTEN}\n", settings
  end

  def test_asks_about_each_kind_that_the_folder_has
    keep("src/a.txt", "")

    assert_equal 0, ask("n", "y").first
    assert_equal "move { jsdoc }\n", settings
    assert_equal ["Move the comments in .txt files? [y/n]", "Move the comments in .web files? [y/n]"], @person.asked
  end

  def test_asks_how_a_kind_moves_before_it_asks_about_the_next
    keep("src/a.txt", "")

    assert_equal 0, ask("y", "markdown", "y").first
    assert_equal BOTH, settings
    assert_equal ["Move the comments in .txt", "RDoc hides what is between", "Move the comments in .web"], @person.asked.map { |text| text.split.first(5).join(" ") }
  end

  def test_writes_nothing_when_one_of_several_questions_gets_no_answer
    keep("src/a.txt", "")

    assert_equal 2, ask("y", "markdown").first
    assert_equal false, File.exist?(File.join(@root, SETTINGS))
  end

  def test_asks_only_about_the_kinds_that_the_folder_has
    FileUtils.remove_entry(File.join(@root, "sig"))
    keep("src/a.txt", "")

    assert_equal 0, ask("y").first
    assert_equal "move { jsdoc }\n", settings
    assert_equal 1, @person.asked.size
  end

  def test_asks_nothing_when_the_command_line_says_it_all
    person = Person.new

    init(prompt: person)

    assert_empty person.asked
  end

  def test_writes_nothing_when_nothing_is_to_move
    before = names

    assert_equal [2, "", said("wrote no settings file: with nothing to move, there is nothing to write")], ask("n")
    assert_equal before, names
    assert_equal 1, @person.asked.size
  end

  def test_a_run_that_gets_no_answer_writes_nothing_and_says_what_to_type
    message = said("wrote no settings file. Say what moves and how: conveyance init rdoc --as=markdown, for pages that RDoc builds, or with --as=written, for pages that YARD builds. For JSDoc comments: conveyance init jsdoc. For Doxygen comments: conveyance init doxygen. For several, such as RDoc and JSDoc: conveyance init rdoc jsdoc --as rdoc=markdown")
    before = names

    [[], ["y"]].each { |words| assert_equal [2, "", message], ask(*words), words.join(" ") }
    assert_equal before, names
  end

  def test_asks_nothing_with_no_input
    assert_equal 2, ask("y", "markdown", asks: false).first
    assert_empty @person.asked
  end

  def test_asks_nothing_when_a_file_is_there
    keep(SETTINGS, "// Ours")

    ask("y", "markdown")

    assert_empty @person.asked
  end

  def test_keeps_a_file_that_appears_while_it_asks
    meanwhile = Person.new("markdown")
    path = File.join(@root, SETTINGS)
    meanwhile.define_singleton_method(:ask) do |question|
      FileUtils.mkdir_p(File.dirname(path))
      File.binwrite(path, "// Saved meanwhile")
      super(question)
    end

    assert_equal 2, init(form: nil, prompt: meanwhile).first
    assert_equal "// Saved meanwhile", settings
  end

  def test_writes_only_in_a_projects_root
    refusal = "isn't a project's root, which has #{SETTINGS}, or lib/ and sig/. Go to the root, or give it with -C"

    assert_refused "lib #{refusal}", folder: "lib"
    assert_refused "there is no folder gone", folder: "gone"
  end

  def test_writes_nothing_outside_the_project
    outside = File.join(@folder, "elsewhere")
    Dir.mkdir(outside)
    File.symlink(outside, File.join(@root, ".config"))

    assert_refused ".config: a link to a folder outside the project. Remove the link."
    assert_empty Dir.children(outside)
  end

  def test_says_when_a_file_is_where_a_folder_goes
    keep(".config", "")

    assert_refused ".config: #{Errno::EEXIST.new.message}. Fix that."
  end

  def test_a_full_disk_leaves_no_file_and_no_draft
    FileUtils.mkdir_p(File.join(@root, ".config/conveyance"))

    File.stub(:binwrite, -> (path, _text) { raise(Errno::ENOSPC, path) }) do
      assert_refused "#{SETTINGS}: #{Errno::ENOSPC.new.message}. Fix that."
    end
  end
end
