# frozen_string_literal: true

module Conveyance
  class Ruby
    class RootFolder < SourceFolder
      def pattern(below) = below

      def relative(file) = file

      def join(file) = file
    end
  end
end
