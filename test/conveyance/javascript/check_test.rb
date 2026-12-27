# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"

class CheckTest < Minitest::Test
  def line(cause) = shown(Conveyance::JavaScript::Check.new(cause:))

  def shown(check)
    place = Conveyance::Place.new(file: "till.js", line: 1)
    Conveyance::Problem.new(place:, message: check.objection).line_from("shop")
  end

  def test_shows_a_file_from_the_same_folder_as_the_comment
    assert_includes line("jsconfig.json"), "because of shop/jsconfig.json. Move"
  end

  def test_shows_a_comment_at_the_top_of_the_file_as_it_is
    assert_includes line("@ts-check"), "because of @ts-check. Move"
  end

  def test_says_what_to_do_about_settings_that_cannot_be_read
    line = shown(Conveyance::JavaScript::PossibleCheck.new(settings: "../tsconfig.json"))

    assert_includes line, "the settings in shop/../tsconfig.json, and Conveyance can't read all of those, since it reads only inside the project. Move"
    assert_operator line, :end_with?, 'If TypeScript doesn\'t check this file, write { "compilerOptions": { "checkJs": false } } in the project\'s jsconfig.json or tsconfig.json instead'
  end
end
