# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Constancy
      # The last part of a type says what is constant.
      TYPE = /\bconst(?:expr)?\b[^*&]*\z/

      private_constant :TYPE

      def initialize(type, traits, source)
        @type = type
        @traits = traits
        @source = source.to_s
      end

      def kept?
        # A constant in C is like any other variable.
        @traits.kind == "variable" && constant? && !SourcePath.new(path: @source).c?
      end

      private def constant? = @type.match?(TYPE) || @traits.on?("constexpr")
    end
  end
end
