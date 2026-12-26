# frozen_string_literal: true

require "conveyance/javascript"
require "timeout"

# The TypeScript that mise.toml lists, for tests that read JavaScript.
module PinnedTypeScript
  FOLDER = IO.popen(%w[mise where http:typescript], &:read).chomp

  def self.path = File.join(FOLDER, "lib", "typescript.js")

  # A reader that a Node.js without an answer can't keep waiting.
  class Reader < Conveyance::JavaScript::Reader
    def answers(sources) = Timeout.timeout(30) { super }
  end

  # One Node.js answers every test, since starting it takes longer than a test.
  LANGUAGE = Conveyance::JavaScript.new(reader: Reader.new(self))
end
