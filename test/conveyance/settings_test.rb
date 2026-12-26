# frozen_string_literal: true

require_relative "../test_helper"

class SettingsTest < Minitest::Test
  def forms(text) = Conveyance::Settings.parse(text).forms

  def assert_mistake(message, text)
    error = assert_raises(Conveyance::FileError, text) { forms(text) }

    assert_equal ".config/conveyance/config.kdl: #{message}.", error.message, text
  end

  def test_reads_the_form_of_what_moves
    assert_equal({ "rdoc" => "markdown" }, forms("move { rdoc as=markdown }"))
    assert_equal({ "rdoc" => "written" }, forms("// Pages by YARD\r\nmove {\r\n    \"rdoc\" as=\"written\" {}\r\n}\r\n"))
  end

  def test_a_file_can_list_nothing
    ["", "// Later", "move", "move {}", "move {\n    /- rdoc as=markdown\n}"].each { |text| assert_empty forms(text), text }
  end

  def test_the_example_is_one
    assert_equal({ "rdoc" => "markdown" }, forms(Conveyance::Settings::EXAMPLE))
  end

  def test_says_what_is_wrong_with_text_that_is_not_kdl_2
    assert_mistake "No closing '}' for child block", "move { rdoc as=markdown"
    assert_mistake "Expected identifier string", "move { rdoc as=true }"
  end

  def test_refuses_a_word_it_does_not_know
    assert_mistake "the file can't have leave, only move", 'leave "lib/shop/vendor"'
    assert_mistake "move can't have jsdoc, only rdoc", "move { jsdoc; }"
    assert_mistake "rdoc can't have markup=tomdoc, only as=markdown or as=written", "move { rdoc markup=tomdoc }"
    assert_mistake "rdoc can't have from, only as=markdown or as=written", 'move { rdoc as=markdown { from "app"; }; }'
  end

  def test_refuses_a_word_in_the_wrong_place
    assert_mistake "move can't have rdoc outside braces, only rdoc", "move rdoc as=markdown"
    assert_mistake "the file can't have rdoc, only move", "rdoc as=markdown"
    assert_mistake "rdoc can't have markdown outside braces, only as=markdown or as=written", "move { rdoc markdown }"
    assert_mistake "rdoc can't have as, only as=markdown or as=written", "move { rdoc { as markdown; }; }"
  end

  def test_refuses_a_value_it_does_not_know
    assert_mistake "rdoc can't have as=html, only as=markdown or as=written", "move { rdoc as=html }"
    assert_mistake "rdoc can't have as=#true, only as=markdown or as=written", "move { rdoc as=#true }"
    assert_mistake 'rdoc can\'t have as="", only as=markdown or as=written', 'move { rdoc as="" }'
  end

  def test_refuses_a_type_annotation
    assert_mistake "the file can't have (a)move, only move", "(a)move"
    assert_mistake "rdoc can't have as=(a)markdown, only as=markdown or as=written", "move { rdoc as=(a)markdown }"
  end

  def test_refuses_a_word_that_is_missing_or_there_twice
    assert_mistake "rdoc needs as=markdown or as=written", "move { rdoc; }"
    assert_mistake "as is there 2 times", "move { rdoc as=written as=markdown }"
    assert_mistake "rdoc is there 3 times", "move { rdoc as=markdown; rdoc as=markdown; rdoc as=written; }"
    assert_mistake "move is there 2 times", "move { rdoc as=markdown }\nmove"
  end

  def test_a_property_has_nothing_in_it
    entry = Ferro::Kdl::KdlDocument.parse("rdoc as=markdown").nodes.first.entries.first

    assert_equal [], Conveyance::SettingsEntry.new(entry).words
  end

  def test_no_node_has_to_be_there
    assert_equal false, Conveyance::Settings::RULE.missing?([])
  end

  def test_gives_the_first_mistake_in_the_file_alone
    assert_mistake "rdoc can't have as=html, only as=markdown or as=written", "move { rdoc as=html; doxygen; }\nleave"
  end
end
