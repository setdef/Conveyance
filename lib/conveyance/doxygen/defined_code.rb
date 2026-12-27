# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DefinedCode
      def initialize(files, comment)
        @code = files.statements(comment.place.file).below(comment.last_line)&.code
      end

      def member = @code&.member

      def declared_by(statements, word)
        parameters = @code&.parameters(word) or return []
        statements.select { |statement| statement.code.parameters(word)&.alike?(parameters) }
      end
    end
  end
end
