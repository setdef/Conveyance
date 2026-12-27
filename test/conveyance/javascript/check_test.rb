# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"

class CheckTest < Minitest::Test
  def line(cause)
    place = Conveyance::Place.new(file: "till.js", line: 1)
    Conveyance::Problem.new(place:, message: Conveyance::JavaScript::Check.new(cause:).objection).line_from("shop")
  end

  def test_shows_a_file_from_the_same_folder_as_the_comment
    assert_includes line("jsconfig.json"), "because of shop/jsconfig.json. Move"
  end

  def test_shows_a_comment_at_the_top_of_the_file_as_it_is
    assert_includes line("@ts-check"), "because of @ts-check. Move"
  end
end
