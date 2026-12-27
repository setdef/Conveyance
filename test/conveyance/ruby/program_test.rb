# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"

class ProgramTest < Minitest::Test
  def same?(one, other) = Conveyance::Ruby::Program.new(text: one).same?(Conveyance::Ruby::Program.new(text: other))

  def test_is_the_same_wherever_its_code_is
    assert same?("# Pays.\ndef pay = \"a\"\n", "\n\ndef pay = \"a\"\n")
  end

  def test_differs_in_code
    refute same?("def pay = 1\n", "def pay = 2\n")
  end

  def test_differs_in_what_a_magic_comment_sets
    refute same?("# encoding: us-ascii\npay\n", "\n# encoding: us-ascii\npay\n")
    refute same?("# frozen_string_literal: true\n\"a\"\n", "\"a\"\n")
    refute same?("# shareable_constant_value: literal\nA = [1]\n", "A = [1]\n")
  end
end
