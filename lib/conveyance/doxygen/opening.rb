# frozen_string_literal: true

require "strscan"

module Conveyance
  class Doxygen
    class Opening
      # A blank line, a label of a class, or a macro on a line of its own that starts or ends a
      # part of the file. None is part of what is below it.
      APART = /\s*\n|(?:(?:public|protected|private|signals|Q_SIGNALS)[\w\s]*:|(?:\w*_)?(?:BEGIN|START|END|DECLS)(?:_\w*)?)(?=\s)/

      # A macro that is all that a line has.
      MACRO = /\w*[A-Z]{2}\w*[ \t]*(?<list>\((?:[^()]++|\g<list>)*\))?[ \t]*\n/

      private_constant :APART, :MACRO

      def initialize(text)
        @text = text
        @scanner = StringScanner.new(text)
        @macros = []
        nil while pass
      end

      def start(type)
        start = @scanner.pos
        start = @macros.pop while @macros.any? && part?(start, type)
        start
      end

      private def pass
        @scanner.skip(/[^\S\n]+/)
        start = @scanner.pos
        return @macros.clear if @scanner.skip(APART)

        @macros << start if @scanner.skip(MACRO)
      end

      private def part?(start, type)
        from = @macros.fetch(-1)
        MacroLine.new(text: @text.byteslice(from...start).to_s).part_of?(TightCode.of(@text.byteslice(start..).to_s), type)
      end
    end
  end
end
