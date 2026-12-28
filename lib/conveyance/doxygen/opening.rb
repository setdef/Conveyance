# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Opening
      # A blank line, a label of a class, or a macro on a line of its own that starts or ends a
      # part of the file. None is part of what is below it.
      APART = /\s*\n|(?:(?:public|protected|private|signals|Q_SIGNALS)[\w\s]*:|(?:\w*_)?(?:BEGIN|START|END|DECLS)(?:_\w*)?)(?=\s)/

      # A macro that is all that a line has, with the space in front of what is below it.
      MACRO = /\w*[A-Z]{2}\w*[ \t]*(?<list>\((?:[^()]|\g<list>)*\))?[ \t]*\n[^\S\n]*/

      # Each begins where the one before it ends. The last one is code when nothing is below it.
      LINE = /\G[^\S\n]*(?:#{APART}|(?<macro>#{MACRO}))(?=\s*\S)/

      private_constant :APART, :MACRO, :LINE

      def initialize(text)
        @macros = []
        @rest = text
        text.scan(LINE) do
          line = Regexp.last_match #: MatchData
          pass(line)
        end
      end

      def code(type)
        code = @rest.lstrip
        @macros.reverse_each do |macro|
          break unless macro.part_of?(TightCode.of(code), type)

          code = "#{macro.text}#{code}"
        end
        code
      end

      private def pass(line)
        @rest = line.post_match
        macro = line[:macro]
        macro ? @macros << MacroLine.new(text: macro) : @macros.clear
      end
    end
  end
end
