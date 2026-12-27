# frozen_string_literal: true

module Conveyance
  class Doxygen
    class OtherAims
      def initialize(namespaces, strays, files)
        @namespaces = namespaces
        @strays = strays
        @files = files
      end

      def of(comment, homes)
        namespace = @namespaces.documented_by(comment.mark)
        namespace ? in_namespace(namespace.name, @namespaces.headers(namespace, homes)) : @strays.of(comment)
      end

      private def in_namespace(name, headers)
        return Aim.new(name:, obstacle: Obstacle.shared) if headers.size > 1

        opening = @files.like(Pattern.new(name.word).namespace, headers)
        Aim.new(name:, statements: opening.take(1)) if opening.any?
      end
    end
  end
end
