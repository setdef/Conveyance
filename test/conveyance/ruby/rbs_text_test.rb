# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"

class RbsTextTest < Minitest::Test
  def declarations(text) = Conveyance::Ruby::RbsText.new(file: "sig/shop.rbs", text:).declarations

  # The names of each declaration in `text`, under the line it starts on.
  def names(text) = declarations(text).to_h { |declaration| [declaration.place.line, declaration.names] }

  # The names of `member`, declared in a class named Till.
  def member_names(member) = names("class Till\n  #{member}\nend\n").fetch(2)

  def comment(text, notice = "")
    place = Conveyance::Place.new(file: "lib/shop.rb", line: 1)
    removal = Conveyance::Edit.new(place:, count: 1, lines: [])
    Conveyance::Comment.new(place:, names: ["Shop"], explained: [], notice:, text:, lines: text.split("\n").map { |line| line.gsub(/^(?=.)/, " ") }, homes: ["sig/shop.rbs"], removal:, revealed: "")
  end

  # The text once the edits that the block makes with its last declaration are in it.
  def revise(text)
    edits = yield declarations(text).last
    Conveyance::Sources.new("sig/shop.rbs" => text).revise(Conveyance::Edits.new(edits))["sig/shop.rbs"]
  end

  def assert_documents(expected, signature, text) = assert_equal(expected, revise(signature) { |declaration| declaration.document(comment(text)) })

  def test_names_what_is_in_a_namespace
    text = "module Shop\n  LIMIT: Integer\n  class Till\n    RATE: Float\n  end\n  Shop::OPEN: bool\nend\nTAX: Float\n"

    assert_equal({ 1 => ["Shop"], 2 => ["Shop::LIMIT"], 3 => ["Shop::Till"], 4 => ["Shop::Till::RATE"], 6 => ["Shop::Shop::OPEN"], 8 => ["TAX"] }, names(text))
  end

  def test_names_what_is_declared_with_its_namespace
    assert_equal({ 1 => ["Shop::Till"], 2 => ["Shop::Till::Bank"], 3 => ["Bank"] }, names("class Shop::Till\n  class Bank end\n  module ::Bank end\nend\n"))
  end

  def test_names_a_method_as_rdoc_does
    assert_equal ["Till#pay"], member_names("def pay: () -> void")
    assert_equal ["Till.pay"], member_names("def self.pay: () -> void")
    assert_equal ["Till.pay", "Till#pay"], member_names("def self?.pay: () -> void")
    assert_equal ["Till.new"], member_names("def initialize: () -> void")
    assert_equal ["Till.new"], member_names("def self.new: () -> instance")
    assert_equal ["Till#initialize_copy"], member_names("def initialize_copy: (self) -> self")
    assert_equal ["Till#take"], member_names("alias take pay")
    assert_equal ["Till.take"], member_names("alias self.take self.pay")
  end

  def test_an_attribute_that_is_written_has_the_name_of_its_writer_too
    assert_equal ["Till#sum"], member_names("attr_reader sum: Integer")
    assert_equal ["Till#sum", "Till#sum="], member_names("attr_writer sum: Integer")
    assert_equal ["Till#sum", "Till#sum="], member_names("attr_accessor sum: Integer")
    assert_equal ["Till.sum"], member_names("attr_reader self.sum: Integer")
  end

  def test_an_interface_declares_nothing_a_comment_can_move_onto
    assert_empty names("interface _Till\n  def pay: () -> void\nend\n")
  end

  def test_two_declarations_that_read_alike_are_not_the_same
    assert_equal 3, declarations("class Till\n  def pay: () -> void\n  def pay: () -> void\nend\n").uniq.size
  end

  def test_has_the_text_of_a_comment_and_not_of_a_blank_one
    text = "# Takes `it`.\n#\n#     code\nclass Till\n  #\n  def pay: () -> void\n  def take: () -> void\nend\n"

    assert_equal ["Takes `it`.\n\n    code", "", ""], declarations(text).map(&:text)
  end

  def test_writes_a_comment_above_the_declaration
    assert_documents "class Till\n  # Takes `it`.\n  #\n  #     code\n  def pay: () -> void\nend\n", "class Till\n  def pay: () -> void\nend\n", "Takes `it`.\n\n    code"
  end

  def test_keeps_the_spaces_that_break_a_line
    assert_documents "# a  \n# b\nclass Till\nend\n", "class Till\nend\n", "a  \nb"
  end

  def test_writes_a_comment_above_the_annotations
    assert_documents "%a{b}\nmodule Shop\n  # Pays.\n  %a{pure}\n  %a{memoized}\n  def pay: () -> void\nend\n", "%a{b}\nmodule Shop\n  %a{pure}\n  %a{memoized}\n  def pay: () -> void\nend\n", "Pays."
  end

  def test_takes_the_comment_off_a_declaration
    text = "class Till\n  # Not its comment.\n\n  # Pays.\n  #\n  # Then:\n  #\n  %a{pure}\n  def pay: () -> void\nend\n"

    assert_equal "class Till\n  # Not its comment.\n\n  %a{pure}\n  def pay: () -> void\nend\n", revise(text, &:undocument)
    assert_equal "class Till\nend\n", revise("class Till\nend\n", &:undocument)
  end

  def test_says_where_rbs_cannot_parse_a_file
    error = assert_raises(Conveyance::Error) { declarations("class Till\n  def x: (\nend\n") }

    assert_equal "sig/shop.rbs:3: not valid RBS (unexpected token for simple type). Correct it.", error.message
  end
end
