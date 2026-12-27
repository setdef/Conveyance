# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MemberAims
      def initialize(names, macros, files)
        @names = names
        @macros = macros
        @files = files
      end

      def of(member, comment)
        name = @names.name(member)
        obstacle = Obstacle.in_source(name, parameter: comment.circumstances.parameter, macro: @macros.include?(name))
        obstacle ? Aim.new(name:, obstacle:) : declared(name, member, comment)
      end

      private def declared(name, member, comment)
        definition = DefinedCode.new(@files, comment)
        statements = DeclaredCode.new(@files, definition).statements(name, @names.places(name))
        return Aim.new(name:, statements:) if statements.any?

        Aim.new(name:, obstacle: Undeclared.new(@files, definition).obstacle(name)) unless member.linkage.unshared?
      end
    end
  end
end
