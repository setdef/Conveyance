# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/move_check"

class MoveCheckTest < Minitest::Test
  PROJECT = { "lib/till.txt" => ["comment\ncode\n", "code\n"] }.freeze

  # Runs a Ruby script of +source+ as the app.
  def check(source)
    Dir.mktmpdir do |folder|
      script = File.join(folder, "app.rb")
      File.write(script, source)
      MoveCheck.new(app: AppCheck::Run.new([RbConfig.ruby, script]), kind: "text", project: PROJECT).call
    end
  end

  def failure(source) = assert_raises(AppCheck::Failure) { check(source) }.message

  def test_passes_an_app_that_leaves_the_files_as_they_should_be
    assert check("File.binwrite('lib/till.txt', %(code\\n)) if ARGV == %w[move text]")
  end

  def test_fails_an_app_that_moves_nothing_or_ends_in_a_problem
    assert_match(%r{\Alib/till\.txt: expected}, failure(""))
    assert_match(/\Amove text exited with 1:\nno Doxygen/, failure("abort 'no Doxygen'"))
  end

  def test_fails_an_app_that_leaves_a_file_in_the_project
    message = failure("File.write('.left', '')")

    assert_match(/\AThe project's files/, message)
    assert_match(/\.left/, message)
  end
end
