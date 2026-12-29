# frozen_string_literal: true

require_relative "../test_helper"

class UnreadFileTest < Minitest::Test
  def mentions?(text, *words) = Conveyance::UnreadFile.new(file: "lib/a.rb", text:, problem: nil).mentions?(words)

  def test_a_file_mentions_what_is_in_its_text_whatever_the_encoding
    assert mentions?("class Shop::Till # Caf\xE9", "Shop", "Till")
    assert mentions?("int pay(void);".encode(Encoding::UTF_16LE), "pay")
    refute mentions?("class Till", "Shop", "Till")
  end

  def test_nobody_knows_what_a_file_without_a_text_mentions
    assert mentions?(nil, "Till")
  end
end
