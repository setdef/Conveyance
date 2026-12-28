# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MacroCall < Data.define(:name, :code)
      def shared = "#{call}=#{made}"

      def kept = "#{call}=static #{made}"

      private def call = "#{name.word}(#{ArgumentList.new(text: code.text).parameters.join(', ')})"

      private def made = code.text.end_with?("{") ? "void x(void)" : "int x"
    end
  end
end
