# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"
require "minitest/mock"

class RdocDirectiveTest < Minitest::Test
  def test_gives_rdoc_no_file_for_the_text_of_a_comment
    given = :nothing
    reading = -> (_text, file, *) do
      given = file
      ["", {}]
    end

    Conveyance::Ruby::QuietComment.stub(:parse, reading) { Conveyance::Ruby::RdocDirective.last_in("Pays.\n") { "" } }

    assert_nil given
  end
end
