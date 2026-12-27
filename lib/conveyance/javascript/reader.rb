# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Reader
      PROGRAM = File.expand_path("reader.mjs", __dir__)

      private_constant :PROGRAM

      def initialize(typescript, root:, node: NodeProgram.installed)
        @typescript = typescript
        @root = root
        @node = node
      end

      def answers(sources)
        texts = sources.to_a
        return [] if texts.empty?

        answers = conversation.ask(texts).map { |facts| Answer.new(facts:) }
        problems = answers.flat_map(&:problems)
        problems.empty? ? answers : raise(FileError.new(problems))
      end

      private def conversation = @conversation ||= Conversation.new(Launch.new(command: [@node.path, "--no-warnings", PROGRAM, @root]), @typescript.facts)
    end
  end
end
