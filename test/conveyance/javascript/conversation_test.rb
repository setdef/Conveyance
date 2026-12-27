# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "timeout"

class ConversationTest < Minitest::Test
  # What comes of asking a program that replies with `reply`, an expression of Ruby that
  # can use the `greeting`.
  def ask(reply)
    script = "greeting = JSON.parse($stdin.gets); while (question = $stdin.gets) do $stdout.puts(JSON.generate(#{reply})); $stdout.flush end"
    conversation = Conveyance::JavaScript::Conversation.new(Conveyance::JavaScript::Launch.new(command: [RbConfig.ruby, "-rjson", "-e", script]), { folder: "/till" })
    Timeout.timeout(30) { conversation.ask([]) }
  end

  def test_the_program_gets_no_variable_that_makes_node_or_typescript_run_another
    variables = %w[NODE_OPTIONS TS_ETW_MODULE_PATH MY_NODE_FOLDER PARTS_LIST]
    variables.each { |name| ENV[name] = "shop" }

    assert_equal %w[MY_NODE_FOLDER PARTS_LIST], ask("{ answers: ENV.keys & #{variables} }").sort
  ensure
    variables.each { |name| ENV.delete(name) }
  end

  def test_the_program_hears_the_greeting_before_the_first_question
    assert_equal ["/till"], ask("{ answers: greeting.values }")
  end

  def test_a_program_that_cannot_answer_says_why
    error = assert_raises(Conveyance::Unready) { ask("{ refusal: 'It is gone' }") }

    assert_equal "the project's TypeScript doesn't start: It is gone. Install the project's packages again on this computer. TypeScript 7 also needs Node.js 20.16 or later", error.message
  end

  def test_reads_utf_8_whatever_the_system_has
    was = Encoding.default_external
    verbose = $VERBOSE
    $VERBOSE = nil
    Encoding.default_external = Encoding::US_ASCII

    assert_equal ["\u00e9"], ask("{ answers: [[233].pack('U*')] }")
  ensure
    Encoding.default_external = was
    $VERBOSE = verbose
  end
end
