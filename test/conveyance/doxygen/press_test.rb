# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"
require "tmpdir"

class DoxygenPressTest < Minitest::Test
  # What Doxygen finds in `texts`: each compound with its members.
  def compounds(texts, settings: {})
    Dir.mktmpdir do |folder|
      press = Conveyance::Doxygen::Press.new(Conveyance::Doxygen::Installation.on_path, Conveyance::Doxygen::Scratch.new(root: folder))
      found = press.compounds(texts, settings)

      assert_empty Dir.children(folder)
      found
    end
  end

  # The members under the name of each compound.
  def pages(texts, **) = compounds(texts, **).transform_keys { |compound| compound["compoundname"] }

  TILL = <<~CPP
    namespace shop {
    /** cvyb0n1e. cvyd0n1e */
    class Till {
      /** cvyb0n2e. cvyd0n2e */
      int pay(const char *name, void (*done)(int)) const;
    };
    }
  CPP

  def test_reads_what_doxygen_says_about_a_member
    pay = pages({ "f0.h" => TILL }).fetch("shop::Till").fetch(0)

    assert_equal ["pay", "int", "function", "yes"], [pay["name"], pay["type"], pay.traits.kind, pay.traits.attributes["const"]]
    assert_equal ["const char *", "void(*)(int)"], pay.types.map { |type| type.sub("* ", "*") }
    assert_equal %w[f0.h 5], pay.location.values_at("file", "line")
    assert_equal [%w[0n2 b], %w[0n2 d]], (pay.marks.map { |mark, half| [mark.number, half] })
  end

  def test_reads_what_doxygen_says_about_a_compound
    file, shop, till = compounds({ "f0.h" => TILL }).keys.sort_by { |compound| compound["compoundname"] }

    assert_equal ["f0.h", "shop", "shop::Till"], [file, shop, till].map { |compound| compound["compoundname"] }
    assert_equal ["class", ["shop"]], [till.traits.kind, file.namespaces]
    assert_equal %w[0n1 0n1], (till.marks.map { |mark, _half| mark.number })
  end

  def test_a_comment_in_the_body_of_a_function_is_not_about_it
    pay = pages({ "f0.c" => "int pay(void)\n{\n  /** cvyb0n1e. cvyd0n1e */\n  return 1;\n}\n" }).fetch("f0.c").fetch(0)

    assert_empty pay.marks
  end

  def test_the_settings_say_what_a_macro_stands_for
    settings = { "PREDEFINED" => '"LIB(x)=x"' }
    texts = { "f0.h" => "LIB(int) pay(int a);\n" }

    assert_equal %w[pay LIB], [settings, {}].map { |given| pages(texts, settings: given).fetch("f0.h").fetch(0)["name"] }
  end

  def test_without_files_there_is_nothing_to_read
    assert_empty pages({})
  end
end
