# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"

class NodeProgramTest < Minitest::Test
  def test_says_how_to_get_node
    error = assert_raises(Conveyance::Unready) { Conveyance::JavaScript::NodeProgram.new(search_path: "", name: "node.exe").path }

    assert_equal "jsdoc comments are read with Node.js, and there is no node.exe on your PATH. Install Node.js from https://nodejs.org/", error.message
    assert_equal "node#{RbConfig::CONFIG['EXEEXT']}", Conveyance::JavaScript::NodeProgram.installed.name
  end
end
