# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/made_up_ruby"

class MovesMadeUpRubyTest < Minitest::Test
  def projects(seed) = Moves::MadeUpRuby.new(seed:, files: 2, comments: 30).projects

  def test_makes_the_same_comments_each_time
    assert_equal projects(1), projects(1)
    refute_equal projects(1), projects(2)
  end

  def test_no_word_is_there_twice
    projects(1).each do |project|
      words = project.files.values.join("\n").scan(/w\d+x/)

      assert_operator words.size, :>, 100
      assert_equal words.uniq, words
    end
  end

  def test_makes_a_project_for_each_markup_and_form_with_a_comment_on_everything
    assert_equal %w[rdoc markdown tomdoc rd].product(%w[written markdown]).map { |markup, form| "made-up #{markup}, seed 1 rdoc --as=#{form}" }, projects(1).map(&:to_s)
    projects(1).each { |project| assert_operator project.files.fetch("lib/file0.rb").scan(/^ *(?:#|=begin)/).size, :>=, 30 }
  end
end
