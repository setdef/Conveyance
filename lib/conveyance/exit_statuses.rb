# frozen_string_literal: true

module Conveyance
  class ExitStatuses
    WIDTH = 80

    def initialize(exit_codes)
      @exit_codes = exit_codes
    end

    def to_s
      return "" if @exit_codes.empty?

      width = @exit_codes.map { |exit_code| exit_code.code.to_s.size }.max
      rows = @exit_codes.map { |exit_code| row(exit_code, width) }
      "Exit status:\n#{rows.join}"
    end

    private

    def row(exit_code, width)
      indent = "  #{' ' * width}  "
      lines = wrap(exit_code.help, WIDTH - indent.size)
      first, *rest = lines
      ["  #{exit_code.code.to_s.ljust(width)}  #{first}\n", *rest.map { |line| "#{indent}#{line}\n" }].join
    end

    # usage-lib wraps its own pages at 80 columns, so the exit statuses wrap there too.
    def wrap(text, width)
      text.split.each_with_object([+""]) do |word, lines|
        if lines.last.empty?
          lines.last << word
        elsif lines.last.size + 1 + word.size <= width
          lines.last << " " << word
        else
          lines << +word
        end
      end
    end
  end
end
