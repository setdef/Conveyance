# frozen_string_literal: true

module Conveyance
  class Doxygen
    class OpenCall < Data.define(:text)
      CALL = /\w+\s*(?<list>\((?:[^()]|\g<list>)*+\))\s*/

      LAST = /#{CALL}\z/

      # What is below can be the rest of a declaration when a type or `static` is in front, and when
      # the call is an attribute of a compiler's. Those have an underscore in front.
      ALONE = /\A\s*(?:(?!_|alignas\b)#{CALL})++\z/

      GOES_ON = /\A\s*(?:\w+[\s*]+)*?#{CALL}\w[^{}]*;\z/

      # Doxygen's preprocessor leaves such calls out by itself.
      LEFT_OUT = /\A(?:\s*[A-Z_][A-Z\d_]+[^\S\n]*\([^()\n]*(?:\([^()\n]*\)[^()\n]*)?\)[^\S\n]*$)+\s*\z/

      # What starts on a later line with a type, defines a constructor there, or is a unit test. A
      # macro in front of it isn't its type. A word in capitals isn't one for sure, since a macro
      # can also be behind the type.
      DECLARATION = /\A\s*\n\s*(?:\[\[|typedef\b|(\w+)::~?\1\b|(?![A-Z\d_]+\s+\w+\s*\z)[\w:]+(?:<[^;]*>)?[\s*&]+\w|(?:\w+_)?(?:TEST|SCENARIO)(?:_\w+)?\s*\z)/

      # Before 1989, a function had the types of its parameters there.
      OLD_PARAMETER = /\([^()]*\b([A-Za-z_]\w*)\b[^()]*\)[^()=]*\b\1\s*(?:\[[^()=]*)?;/

      private_constant :CALL, :LAST, :ALONE, :GOES_ON, :LEFT_OUT, :DECLARATION, :OLD_PARAMETER

      def ends_above?(code) = code.match?(DECLARATION) && head?(ALONE, with(code))

      def takes?(code) = code.match?(/\A\s*[\w~\[]/) && head?(LAST, with(code))

      def goes_on? = head?(GOES_ON, text)

      private def with(code) = "#{text}#{code};"

      private def head?(pattern, statement) = text.match?(pattern) && !text.match?(LEFT_OUT) && !statement.match?(OLD_PARAMETER)
    end
  end
end
