# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MacroCall < Data.define(:name, :code)
      # More than one argument.
      SEVERAL = /\A\w+\([^()]*,/

      private_constant :SEVERAL

      def shared = "#{call}=#{made}"

      def kept = "#{call}=static #{made}"

      private def call = "#{name.word}(x#{', ...' if code.match?(SEVERAL)})"

      private def made = code.text.end_with?("{") ? "void x(void)" : "int x"
    end
  end
end
