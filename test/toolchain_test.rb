# frozen_string_literal: true

require_relative "test_helper"

# The pins of the tools that build and check the app, in the files of the two
# programs that read them: mise and Fledge.
class ToolchainTest < Minitest::Test
  def test_fledge_builds_the_app_on_the_release_of_ruby_that_the_gate_runs_on
    pinned = read("mise.toml")[%r{^"github:outfit-rb/builds" = \{ version = "([^"]+)"}, 1]
    chosen = read("fledge.kdl")[%r{^ruby "outfit-rb/builds" release="([^"]+)"$}, 1]

    refute_nil pinned
    assert_equal pinned, chosen
  end

  private def read(path) = File.read(File.expand_path("../#{path}", __dir__), encoding: Encoding::UTF_8)
end
