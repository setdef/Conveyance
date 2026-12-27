# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"

class DocumentationTest < Minitest::Test
  def documentation(files, **options)
    texts = files.map { |file, text| file.end_with?(".rbs") ? Conveyance::Ruby::RbsText.new(file:, text:) : Conveyance::Ruby::RubyText.new(file, text) }
    Conveyance::Ruby::Documentation.new(RDoc::Options.new(options.transform_keys(&:to_s)), texts)
  end

  # The names of everything `code` documents.
  def names(code, **) = documentation({ "lib/shop.rb" => code }, **).subjects.map(&:name)

  # The text of each comment in `code`, under the names of what it documents.
  def comments(code)
    documentation({ "lib/shop.rb" => code }).subjects.to_h { |subject| [subject.name, subject.comments.map(&:text)] }
  end

  def test_names_everything_in_a_class
    code = "module Shop\n  class Till\n    LIMIT = 5\n    attr_reader :sum\n    def initialize = nil\n    def pay = 1\n    def self.open = 1\n    alias take pay\n  end\nend\n"

    assert_equal ["Shop", "Shop::Till", "Shop::Till#pay", "Shop::Till#sum", "Shop::Till#take", "Shop::Till.new", "Shop::Till.open", "Shop::Till::LIMIT"], names(code).sort
  end

  def test_names_what_is_outside_every_class
    assert_equal ["LIMIT", "Object", "Object#pay"], names("LIMIT = 5\ndef pay = 1\n").sort
  end

  def test_leaves_out_what_the_options_hide
    code = "class Till\n  private def pay = 1\nend\n"

    assert_equal ["Till"], names(code)
    assert_equal ["Till", "Till#pay"], names(code, visibility: :private)
  end

  def test_has_the_comments_on_each_subject
    code = "# Pays.\nclass Till\n  # Two.\n  attr_reader :cash, :card\n  # Most.\n  LIMIT = 5\n  def pay = 1\nend\n\n# Pays again.\nclass Till\nend\n"

    assert_equal({ "Till" => ["Pays.", "Pays again."], "Till::LIMIT" => ["Most."], "Till#pay" => [], "Till#cash" => ["Two."], "Till#card" => ["Two."] }, comments(code))
  end

  # The text of each entry in `files`, by its name, as the names and comments of its subjects.
  def entries(files) = documentation(files).entries { |subject| "#{subject.name}: #{subject.comments.map(&:text).join}" }

  def test_has_each_subject_once_when_a_class_has_another_name
    files = { "lib/shop.rb" => "class Till\n  # Takes it.\n  def pay = 1\nend\n# Old name.\nRegister = Till\n" }

    assert_equal ["Object", "Register", "Till", "Till#pay"], documentation(files).subjects.map(&:name).sort
    assert_equal "Register: Old name.", entries(files).fetch("Register").text
  end

  def test_an_entry_has_what_the_code_and_its_signature_say
    entries = entries({ "lib/shop.rb" => "\n# Pays.\nclass Till\n  # Takes it.\n  def pay = 1\n  def take = 1\nend\n", "sig/shop.rbs" => "class Till\n  # Gives `it`.\n  def take: () -> void\nend\n" })

    assert_equal ["Till: Pays.", "Till#pay: Takes it.", "Till#take: Gives `it`."], entries.fetch_values("Till", "Till#pay", "Till#take").map(&:text)
    assert_equal ["sig/shop.rbs:1", "lib/shop.rb:5"], entries.fetch_values("Till", "Till#pay").map { |entry| entry.place.to_s }
  end

  def test_a_constant_that_a_signature_declares_as_a_class_is_one_entry
    entries = entries({ "lib/shop.rb" => "# Money.\nCoin = Data.define(:size)\n", "sig/shop.rbs" => "# Round.\nclass Coin < Data\nend\n" })

    assert_equal ["Coin: Money.", "Coin: Round."], entries.fetch("Coin").text.lines(chomp: true).sort
  end

  def test_a_module_that_no_file_opens_has_an_entry_without_a_place
    assert_equal ":0", entries({ "lib/shop.rb" => "class Shop::Till\nend\n" }).fetch("Shop").place.to_s
  end
end
