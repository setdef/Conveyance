# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Constancy < Data.define(:definition, :source)
      # The last part of a type says what is constant.
      TYPE = /\bconst(?:expr)?\b[^*&]*\z/

      private_constant :TYPE

      def kept? = definition.kind == "variable" && constant? && !SourcePath.new(path: source.to_s).c?

      private def constant? = definition["type"].match?(TYPE) || definition.on?("constexpr")
    end
  end
end
