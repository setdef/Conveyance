# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Conversation
      REMEDY = "Install the project's packages again on this computer. TypeScript 7 also needs Node.js 20.16 or later"

      private_constant :REMEDY

      def initialize(launch, greeting)
        @launch = launch
        @greeting = greeting
      end

      def ask(question)
        program.puts(JSON.generate(question))
        reply = JSON.parse(program.gets || raise("Node.js ended without an answer"), symbolize_names: true)
        reply.fetch(:answers) { raise Unready, "the project's TypeScript doesn't start: #{reply.fetch(:refusal)}. #{REMEDY}" }
      end

      # It ends when Conveyance does, since its input ends then.
      private def program = @program ||= @launch.program.tap { |program| program.puts(JSON.generate(@greeting)) }
    end
  end
end
