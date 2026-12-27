# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Words
      MARKS = %r{\*+/\s*\z|^[ \t]*/{4,}[ \t]*$|^[ \t]*(?:/\*+/)?(?://[/!]<?|/\*(?:\*+|!)<?|\*(?!/))?[ \t]?|[ \t]+$}

      # What Doxygen prints as it is written.
      EXAMPLE = /[\\@](code|verbatim)\b.*?[\\@]end\1\b/m

      SECTION = /(?<![\\@])[\\@](cond\b[\w !&|()]*|endcond\b)/

      NOTICE = /#{Copyright::NOTICE}|^[\\@](?:copyright|license)\b|\bSPDX-/

      DIRECTIVE = /
        \bNOLINT(?:NEXTLINE|BEGIN|END)?\b.*$
        | ^(?:clang-format[ ](?:on|off)|cppcheck-suppress|coverity\[|GCOVR?_EXCL_|LCOV_EXCL_|IWYU[ ]pragma|lint[ ][-+!]|NOSONAR).*$
      /x

      private_constant :MARKS, :EXAMPLE, :SECTION, :NOTICE, :DIRECTIVE

      def self.in(comment) = new(comment.gsub(MARKS, "").strip)

      def initialize(text)
        @text = text
        @prose = text.gsub(EXAMPLE, "")
      end

      def section = @prose[SECTION, 1]

      def notice? = @text.match?(NOTICE)

      def directive? = @text.match?(DIRECTIVE)

      def about_code?(vocabulary, alone:)
        # A notice by itself is about the file. One in the comment on something may not be.
        documentation? && !vocabulary.elsewhere?(@prose) && !section && !(alone && notice?)
      end

      def to_s = @text

      private def documentation? = @text.gsub(DIRECTIVE, "").match?(/[[:alnum:]]/)
    end
  end
end
