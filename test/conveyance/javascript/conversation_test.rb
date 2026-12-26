# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "timeout"

class ConversationTest < Minitest::Test
  # What a program that answers with `answer`, an expression of Ruby, says to
  # `question`.
  def ask(answer, question = nil)
    script = "while (question = $stdin.gets) do $stdout.puts(JSON.generate(#{answer})); $stdout.flush end"
    conversation = Conveyance::JavaScript::Conversation.new([RbConfig.ruby, "-rjson", "-e", script])
    Timeout.timeout(30) { conversation.ask(question) }
  end

  def test_the_program_gets_no_variable_that_makes_node_or_typescript_run_another
    variables = %w[NODE_OPTIONS TS_ETW_MODULE_PATH MY_NODE_FOLDER PARTS_LIST]
    variables.each { |name| ENV[name] = "shop" }

    assert_equal %w[MY_NODE_FOLDER PARTS_LIST], ask("ENV.keys & #{variables}").sort
  ensure
    variables.each { |name| ENV.delete(name) }
  end

  def test_reads_utf_8_whatever_the_system_has
    was = Encoding.default_external
    verbose = $VERBOSE
    $VERBOSE = nil
    Encoding.default_external = Encoding::US_ASCII

    assert_equal ["\u00e9"], ask("[233].pack('U*').then { |text| [text] }")
  ensure
    Encoding.default_external = was
    $VERBOSE = verbose
  end
end
