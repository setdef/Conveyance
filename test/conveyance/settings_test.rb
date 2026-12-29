# frozen_string_literal: true

require_relative "../test_helper"

class SettingsTest < Minitest::Test
  def forms(text) = Conveyance::Settings.parse(text).listed.transform_values(&:form)

  def folders(text) = Conveyance::Settings.parse(text).listed.values.flat_map { |kind| [kind.folders.from, kind.folders.to] }

  def assert_mistake(message, text)
    error = assert_raises(Conveyance::FileError, text) { forms(text) }

    assert_equal ".config/conveyance/config.kdl: #{message}.", error.message, text
  end

  def test_reads_the_form_of_what_moves
    assert_equal({ "rdoc" => "markdown" }, forms("move { rdoc as=markdown }"))
    assert_equal({ "rdoc" => "written" }, forms("// Pages by YARD\r\nmove {\r\n    \"rdoc\" as=\"written\" {}\r\n}\r\n"))
  end

  def test_reads_the_folders_of_what_moves
    assert_equal [%w[app lib], ["sig"]], folders(%(move { rdoc as=markdown { from "app" "lib"; to "sig"; }; }))
    assert_equal [["app", "."], ["sig", ""]], folders(%(move { rdoc as=markdown { from "./app/" "app/.."; to "sig/" ""; }; }))
    assert_equal [["my app", "true"], []], folders(%(move { rdoc as=markdown { from "my app" "true"; }; }))
    assert_equal [[], []], folders("move { rdoc as=markdown }")
    assert_equal [[], []], folders("move { jsdoc }")
    assert_equal [], folders("")
  end

  def test_refuses_what_is_not_a_folder
    assert_mistake "from needs a folder", "move { rdoc as=markdown { from; }; }"
    assert_mistake "to needs a folder", "move { rdoc as=markdown { to {}; }; }"
    assert_mistake "from can't have 1", "move { rdoc as=markdown { from 1; }; }"
    assert_mistake "from can't have #true", "move { rdoc as=markdown { from #true; }; }"
    assert_mistake "from can't have (a)app", 'move { rdoc as=markdown { from (a)"app"; }; }'
    assert_mistake "from can't have under", "move { rdoc as=markdown { from under=app; }; }"
    assert_mistake "from can't have lib", 'move { rdoc as=markdown { from "app" { lib; }; }; }'
    assert_mistake "from is there 2 times", "move { rdoc as=markdown { from app; from lib; }; }"
    assert_mistake 'rdoc can\'t have from=app. Write it in braces after rdoc\'s as, such as { from "app" "lib" }', "move { rdoc as=markdown from=app }"
  end

  def test_a_file_can_list_nothing
    ["", "// Later", "move", "move {}", "move {\n    /- rdoc as=markdown\n}"].each { |text| assert_empty forms(text), text }
  end

  def test_reads_a_kind_that_has_no_forms
    assert_equal({ "jsdoc" => nil }, forms("move { jsdoc }"))
    assert_equal({ "doxygen" => nil }, forms("move { doxygen }"))
    assert_equal({ "rdoc" => "written", "jsdoc" => nil }, forms("move { rdoc as=written; jsdoc; }"))
    assert_mistake "jsdoc can't have as=markdown", "move { jsdoc as=markdown }"
    assert_mistake "jsdoc can't have from", 'move { jsdoc { from "src"; }; }'
  end

  def test_says_what_is_wrong_with_text_that_is_not_kdl_2
    assert_mistake "No closing '}' for child block", "move { rdoc as=markdown"
    assert_mistake "Expected identifier string", "move { rdoc as=true }"
  end

  def test_refuses_a_word_it_does_not_know
    assert_mistake "the file can't have ignore, only move or leave", 'ignore "lib/shop/vendor"'
    assert_mistake "the file can't have ignore, only move or leave", "ignore a\nignore b"
    assert_mistake "move can't have tsdoc, only rdoc, jsdoc, or doxygen", "move { tsdoc; }"
    assert_mistake "rdoc can't have markup=tomdoc, only as=markdown or as=written, from, or to", "move { rdoc markup=tomdoc }"
  end

  def test_refuses_a_word_in_the_wrong_place
    assert_mistake "move can't have rdoc outside braces. Write move { rdoc as=markdown } or move { rdoc as=written }", "move rdoc as=markdown"
    assert_mistake "the file can't have rdoc. Write move { rdoc as=markdown } or move { rdoc as=written }", "rdoc as=markdown"
    assert_mistake "rdoc can't have markdown outside braces, only as=markdown or as=written, from, or to", "move { rdoc markdown }"
    assert_mistake "rdoc can't have as, only as=markdown or as=written, from, or to", "move { rdoc { as markdown; }; }"
  end

  def test_says_how_to_write_a_word_that_is_only_in_braces
    assert_mistake "move can't have jsdoc outside braces. Write move { jsdoc }", "move jsdoc"
    assert_mistake "the file can't have jsdoc. Write move { jsdoc }", "jsdoc"
    assert_mistake "the file can't have doxygen. Write move { doxygen }", "doxygen"
    assert_mistake 'the file can\'t have to. Write it in braces after rdoc\'s as, such as { to "sig" }', 'to "types"'
    assert_mistake 'move can\'t have from. Write it in braces after rdoc\'s as, such as { from "app" "lib" }', 'move { from "app"; }'
    assert_mistake "move can't have rdoc=markdown. Write move { rdoc as=markdown } or move { rdoc as=written }", "move rdoc=markdown"
  end

  def test_refuses_a_value_it_does_not_know
    assert_mistake "rdoc can't have as=html, only as=markdown or as=written, from, or to", "move { rdoc as=html }"
    assert_mistake "rdoc can't have as=#true, only as=markdown or as=written, from, or to", "move { rdoc as=#true }"
    assert_mistake 'rdoc can\'t have as="", only as=markdown or as=written, from, or to', 'move { rdoc as="" }'
  end

  def test_refuses_a_type_annotation
    assert_mistake "the file can't have (a)move, only move or leave", "(a)move"
    assert_mistake "rdoc can't have as=(a)markdown, only as=markdown or as=written, from, or to", "move { rdoc as=(a)markdown }"
  end

  def test_refuses_a_word_that_is_missing_or_there_twice
    assert_mistake "rdoc needs as=markdown or as=written", "move { rdoc; }"
    assert_mistake "as is there 2 times", "move { rdoc as=written as=markdown }"
    assert_mistake "rdoc is there 3 times", "move { rdoc as=markdown; rdoc as=markdown; rdoc as=written; }"
    assert_mistake "move is there 2 times", "move { rdoc as=markdown }\nmove"
    assert_mistake "move is there 2 times", "move\nmove\nleave a\nleave b"
  end

  def node(text) = Conveyance::SettingsNode.all(Ferro::Kdl::KdlDocument.parse(text)).first

  def test_a_property_has_nothing_in_it
    assert_equal [], node("rdoc as=markdown").words.first.words
  end

  def test_the_form_of_a_kind_is_its_first_as
    assert_equal Conveyance::KindSettings.new(form: "written"), Conveyance::KindSettings.from(node("rdoc as to=sig as=written as=markdown"))
  end

  def left(text) = Conveyance::Settings.parse(text).left

  def test_reads_the_files_and_folders_to_leave_alone
    assert_equal ["lib/shop/vendor", "sig/*"], left(%(move { rdoc as=markdown }\nleave "lib/shop/vendor" "sig/*"))
    assert_equal ["lib"], left("leave lib")
    assert_equal ["lib/vendor", "../elsewhere", ".", "/tmp", ""], left('leave "./lib//vendor/" "lib/../../elsewhere" "./" "/tmp/" ""')
    assert_equal [], left("move { jsdoc }")
    assert_equal [], Conveyance::NoSettings.new.left
  end

  def test_says_how_to_write_what_leave_takes
    example = 'such as leave "lib/vendor" "sig/generated"'

    assert_mistake "leave needs a file or folder, #{example}", "leave"
    assert_mistake "leave needs a file or folder, #{example}", "leave {}"
    assert_mistake "leave can't have 1, only files and folders, #{example}", "leave 1"
    assert_mistake "leave can't have under, only files and folders, #{example}", "leave under=lib"
    assert_mistake "leave can't have lib, only files and folders, #{example}", "leave { lib; }"
    assert_mistake "leave is there 2 times. Write every file and folder after one leave, #{example}", %(leave "a"\nleave "b"\nmove\nmove)
  end

  def test_says_where_leave_goes
    remedy = 'Write it outside move, on a line of its own, such as leave "lib/vendor"'

    assert_mistake "move can't have leave. #{remedy}", 'move { leave "lib"; }'
    assert_mistake "rdoc can't have leave. #{remedy}", 'move { rdoc as=markdown { leave "lib"; }; }'
  end

  def test_a_project_without_settings_lists_nothing
    assert_equal [], Conveyance::NoSettings.new.kinds
  end

  def test_no_node_has_to_be_there
    assert_equal [false, false], [Conveyance::Settings::RULE, Conveyance::SettingsRule.new(name: "jsdoc")].map(&:required?)
  end

  def test_gives_the_first_mistake_in_the_file_alone
    assert_mistake "rdoc can't have as=html, only as=markdown or as=written, from, or to", "move { rdoc as=html; doxygen; }\nleave"
  end
end
