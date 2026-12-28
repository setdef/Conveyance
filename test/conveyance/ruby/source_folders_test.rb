# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"
require "minitest/mock"
require "stringio"
require "tmpdir"

# Runs on a project whose settings name the folders of its code and signatures.
class SourceFoldersTest < Minitest::Test
  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "shop")
    Dir.mkdir(@root)
  end

  def teardown = FileUtils.remove_entry(@folder)

  def keep(files)
    files.each do |file, text|
      path = File.join(@root, file)
      FileUtils.mkdir_p(File.dirname(path))
      File.binwrite(path, text)
    end
  end

  def read(file) = File.binread(File.join(@root, file))

  def settle(words) = keep(".config/conveyance/config.kdl" => "move { rdoc as=written { #{words}; }; }\n")

  # The status and both streams of a run.
  def run_in(action = "move")
    out = StringIO.new
    err = StringIO.new
    console = Conveyance::Console.new(out:, err:)
    session = Conveyance::Session.new(console:, kinds: Conveyance::Kinds.new(all: [Conveyance::Ruby::Kind.new]), current: @root, prompt: nil)
    move = Conveyance::CommandText.new(kinds: [], forms: {}, folder: ".", paths: [])
    status = Conveyance::Run.new(action:, move:, quiet: false).answer(session)
    [status, out.string, err.string]
  end

  def said(text) = "conveyance: #{text}\n"

  def application
    keep(
      "app/models/order.rb" => "class Order\n  # Pays.\n  def pay = 1\nend\n",
      "app/jobs/bill.rb" => "class Bill\n  # Sends it.\n  def send_it = 1\nend\n",
      "lib/shop.rb" => "# Sells.\nmodule Shop\nend\n",
      "sig/models/order.rbs" => "class Order\n  def pay: () -> Integer\nend\n",
      "sig/jobs/bill.rbs" => "class Bill\n  def send_it: () -> Integer\nend\n",
      "sig/shop.rbs" => "module Shop\nend\n",
      "sig/extensions.rbs" => "module Shop\nend\n"
    )
  end

  MOVES = <<~LINES
    app/jobs/bill.rb:2: Bill#send_it -> sig/jobs/bill.rbs:2
    app/models/order.rb:2: Order#pay -> sig/models/order.rbs:2
    lib/shop.rb:1: Shop -> sig/shop.rbs:1
  LINES

  def test_moves_and_checks_the_comments_of_an_application
    application
    settle('from "app" "lib"')

    assert_equal [1, MOVES, said("3 doc comments would move")], run_in("check")
    assert_equal [0, MOVES, said("moved 3 doc comments")], run_in
    assert_equal "class Order\n  # Pays.\n  def pay: () -> Integer\nend\n", read("sig/models/order.rbs")
    assert_equal "class Order\n  def pay = 1\nend\n", read("app/models/order.rb")
    assert_equal [0, "", said("every doc comment is on its declaration")], run_in("check")
  end

  def test_a_folder_given_twice_or_inside_another_is_read_once
    application
    settle('from "app/models" "app" "./app/" "lib" "app/jobs"; to "sig" "sig/jobs" "sig"')

    assert_equal [0, MOVES, said("moved 3 doc comments")], run_in
  end

  def test_the_root_can_be_a_folder_of_the_implementation
    keep("app/a.rb" => "# Pays.\nclass Till\nend\n", "sig/app/a.rbs" => "class Till\nend\n", "sig/other.rbs" => "class Till\nend\n")
    settle('from "." "app"')

    assert_equal [0, "app/a.rb:1: Till -> sig/app/a.rbs:1\n", said("moved 1 doc comment")], run_in
  end

  def test_a_folder_of_signatures_can_be_named_something_else
    keep("src/a.rb" => "# Pays.\nclass Till\nend\n", "types/a.rbs" => "class Till\nend\n")
    settle('from "src"; to "types"')

    assert_equal [0, "src/a.rb:1: Till -> types/a.rbs:1\n", said("moved 1 doc comment")], run_in
  end

  def test_a_comment_goes_to_the_one_folder_of_signatures_that_has_it
    keep("lib/a.rb" => "# Pays.\nclass Till\nend\n", "other/a.rbs" => "class Till\nend\n", "sig/b.rbs" => "class Till\nend\n", "sig/.keep" => "")
    settle('to "sig" "other"')

    assert_equal [0, "lib/a.rb:1: Till -> other/a.rbs:1\n", said("moved 1 doc comment")], run_in
  end

  def test_two_homes_that_declare_a_name_stop_the_run
    keep("lib/a.rb" => "# Pays.\nclass Till\nend\n", "other/a.rbs" => "class Till\nend\n", "sig/a.rbs" => "class Till\nend\n")
    settle('to "sig" "other"')

    status, out, err = run_in

    assert_equal [2, ""], [status, out]
    assert_equal "lib/a.rb:1: Till is declared at other/a.rbs:1 and sig/a.rbs:1. Keep one of them.\n#{said('changed no file: 1 of 1 doc comment can\'t move')}", err
    assert_equal "class Till\nend\n", read("sig/a.rbs")
  end

  def test_a_message_names_every_home
    keep("lib/a.rb" => "# Pays.\nclass Till\nend\n", "other/.keep" => "", "sig/.keep" => "")
    settle('to "sig" "other"')

    assert_equal "lib/a.rb:1: Till has no declaration. Declare it in sig/a.rbs or other/a.rbs.\n#{said('changed no file: 1 of 1 doc comment can\'t move')}", run_in.last
  end

  def test_says_what_is_wrong_with_every_folder
    keep("lib/a.rb" => "# Pays.\nclass Till\nend\n", "sig/a.rbs" => "class Till\nend\n")
    Dir.mkdir(File.join(@folder, "elsewhere"))
    settle('from "lib" "../elsewhere" "/tmp" "" ".."; to "sig"')
    settings = Conveyance::Settings::FILE

    assert_equal [2, "", <<~LINES], run_in
      #{settings}: ../elsewhere leads out of the project. Name a folder in it.
      #{settings}: "/tmp" isn't a path from the project's root. Name a folder in the project.
      #{settings}: "" isn't a path from the project's root. Name a folder in the project.
      #{settings}: .. leads out of the project. Name a folder in it.
      conveyance: changed no file: 4 problems, and this version moves doc comments only once every problem is solved
    LINES
    assert_equal "# Pays.\nclass Till\nend\n", read("lib/a.rb")
  end

  def test_a_folder_that_is_not_there_is_a_problem
    keep("lib/a.rb" => "# Pays.\nclass Till\nend\n", "sig/a.rbs" => "class Till\nend\n")
    settle('from "lib" "app" "lib/a.rb"; to "sig" "types"')

    status, out, err = run_in
    settings = Conveyance::Settings::FILE

    assert_equal [2, ""], [status, out]
    assert_match(%r{\A#{settings}: from has app: .+\. Fix that\.\n#{settings}: from has lib/a\.rb: .+\. Fix that\.\n#{settings}: to has types: .+\. Fix that\.\nconveyance: changed no file: 3 problems, and this version moves doc comments only once every problem is solved\n\z}, err)
  end

  def test_a_folder_that_no_settings_give_is_not_said_to_be_from_them
    keep("lib/a.rb" => "# Pays.\nclass Till\nend\n", "types/a.rbs" => "class Till\nend\n")
    settle('from "lib"')

    assert_match(/\Asig: .+\. Fix that\.\n/, run_in.last)
  end

  # Where capitals don't count, `App` finds the folder `app`. Elsewhere it isn't there.
  def test_a_folder_with_other_capitals_is_a_problem
    keep("app/a.rb" => "# Pays.\nclass Till\nend\n", "sig/a.rbs" => "class Till\nend\n")
    settle('from "App"')

    status, out, err = run_in

    assert_equal [2, ""], [status, out]
    assert_match(/\A#{Regexp.escape(Conveyance::Settings::FILE)}: from has App: /, err)
    assert_equal "# Pays.\nclass Till\nend\n", read("app/a.rb")
  end

  # Stands in for a system where capitals don't count, on which `app` also finds
  # the folder `App`.
  def test_a_folder_that_the_system_finds_under_other_capitals_is_a_problem
    keep("app/a.rb" => "# Pays.\nclass Till\nend\n", "sig/a.rbs" => "class Till\nend\n")
    settle('from "app"')
    glob = Dir.method(:glob)
    other = -> (pattern, **options) { (pattern == "app") ? ["App"] : glob.call(pattern, **options) }

    Dir.stub(:glob, other) do
      assert_match(/\A#{Regexp.escape(Conveyance::Settings::FILE)}: from has app: not spelled as the folder is\. /, run_in.last)
    end
  end

  # Windows can't have a folder whose name ends in two dots, so no disk here.
  def test_a_name_with_two_dots_at_an_end_is_in_the_project
    %w[..cache v1.. v1../a].each { |path| assert_nil Conveyance::FolderFault.new(path:, noun: "folder").message, path }
  end

  def test_the_root_can_be_the_folder_of_the_signatures
    keep("lib/a.rb" => "# Pays.\nclass Till\nend\n", "a.rbs" => "class Till\nend\n", "b.rbs" => "class Till\nend\n")
    settle('to "."')

    assert_equal [0, "lib/a.rb:1: Till -> a.rbs:1\n", said("moved 1 doc comment")], run_in
  end

  def test_a_comment_needs_a_declaration_while_one_of_its_homes_is_not_left_alone
    keep("lib/a.rb" => "# Pays.\nclass Till\nend\n", "sig/.keep" => "", "other/.keep" => "")
    keep(".config/conveyance/config.kdl" => %(move { rdoc as=written { to "sig" "other"; }; }\nleave "other"\n))

    assert_equal "lib/a.rb:1: Till has no declaration. Declare it in sig/a.rbs.\n#{said('changed no file: 1 of 1 doc comment can\'t move')}", run_in.last
  end

  def test_the_root_and_folders_with_marks_are_spelled_as_they_are
    keep("app/{a}/b.rb" => "# Pays.\nclass Till\nend\n", "sig/a.rbs" => "class Till\nend\n")
    settle('from "app/{a}" "."')

    assert_equal [0, "app/{a}/b.rb:1: Till -> sig/a.rbs:1\n", said("moved 1 doc comment")], run_in
  end

  def test_a_folder_that_links_out_of_the_project_is_a_problem
    keep("lib/a.rb" => "# Pays.\nclass Till\nend\n", "sig/a.rbs" => "class Till\nend\n")
    FileUtils.mkdir_p(File.join(@folder, "elsewhere", "deep"))
    File.binwrite(File.join(@folder, "elsewhere", "b.rb"), "# Lends.\nclass Bank\nend\n")
    File.symlink(File.join(@folder, "elsewhere"), File.join(@root, "app"))
    settle('from "./app/" "lib"')

    assert_equal "#{Conveyance::Settings::FILE}: from has app: a link to a folder outside the project. Remove the link.\n#{said('changed no file: 1 problem, and this version moves doc comments only once every problem is solved')}", run_in.last
  end

  def test_a_folder_name_is_not_a_pattern
    keep("app[1][2]/a.rb" => "# Pays.\nclass Till\nend\n", "app12/b.rb" => "# Lends.\nclass Bank\nend\n", "sig/a.rbs" => "class Till\nend\n", "sig/b.rbs" => "class Bank\nend\n")
    settle('from "app[1][2]"')

    assert_equal [0, "app[1][2]/a.rb:1: Till -> sig/a.rbs:1\n", said("moved 1 doc comment")], run_in
  end

  def test_reads_the_lists_of_the_folders_above
    keep("src/.document" => "main\n", "src/main/.document" => "a.rb\n", "src/main/a.rb" => "# Pays.\nclass Till\nend\n", "src/main/b.rb" => "# Lends.\nclass Bank\nend\n", "sig/a.rbs" => "class Till\nend\n", "sig/b.rbs" => "class Bank\nend\n")
    settle('from "src/main"')

    assert_equal [0, "src/main/a.rb:1: Till -> sig/a.rbs:1\n", said("moved 1 doc comment")], run_in
  end

  def test_a_home_that_rdoc_leaves_out_stops_the_run
    keep("app/a.rb" => "# Pays.\nclass Till\nend\n", "types/a.rbs" => "class Till\nend\n", ".rdoc_options" => "exclude:\n- types\n")
    settle('from "app"; to "types"')

    assert_match "app/a.rb:1: Till would go to types/a.rbs, which RDoc leaves out of the documentation.", run_in.last
  end
end
