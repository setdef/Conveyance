# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Conversation
      # With variables such as NODE_OPTIONS, Node.js runs other programs first, and
      # TypeScript 4.9 runs the one in TS_ETW_MODULE_PATH.
      MEDDLING = /\A(?:NODE|TS)_/i

      private_constant :MEDDLING

      def initialize(command)
        @command = command
      end

      def ask(question)
        program.puts(JSON.generate(question))
        JSON.parse(program.gets || raise("Node.js ended without an answer"), symbolize_names: true)
      end

      # It ends when Conveyance does, since its input ends then.
      private def program = @program ||= IO.popen(ENV.keys.grep(MEDDLING).to_h { |name| [name, nil] }, @command, "r+", encoding: Encoding::UTF_8)
    end
  end
end
