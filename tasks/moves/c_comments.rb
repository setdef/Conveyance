# frozen_string_literal: true

module Moves
  # How Doxygen comments are written in C and C++, read from the text alone, so that
  # nothing here goes by what Conveyance or Doxygen takes a comment for.
  module CComments
    COMMENT = %r{/\*[*!](?!/).*?\*/|//[/!][^\n]*}m

    # The paths of signature files.
    SIGNATURES = /\.(?:h|hh|hpp|hxx|h\+\+)\z/i

    # Lines of these right below one another are one comment.
    LINE_COMMENT = %r{\A\s*//[/!]}

    # How many lines the comment has that starts at +index+ of +lines+.
    def self.height(lines, index)
      rest = lines.drop(index)
      together = rest.take_while { |line| line.match?(LINE_COMMENT) }.size
      together.zero? ? block_height(rest) : together
    end

    # Up to the line that closes what is open, since a row of stars can close and
    # open a comment on one line. Behind code, a comment is the rest of its line.
    def self.block_height(lines)
      open = false
      last = lines.index do |line|
        mark = line.scan(%r{/\*|\*/}).last
        open = (mark == "/*") if mark
        !open
      end
      (last || (lines.size - 1)) + 1
    end
    private_class_method :block_height

    # What each line of a comment says. It gets the margin of its declaration, so the
    # margin doesn't count, and neither does code in front of the comment.
    def self.said(lines) = lines.join.scan(COMMENT).flat_map(&:lines).map { |line| "#{line.strip}\n" }

    # The line that a comment on the declaration at +number+ goes above.
    def self.top(_lines, number) = number

    # The text of the declaration that starts on line +number+, to its end or to
    # where its body starts.
    def self.declaration(lines, number)
      rest = lines.drop(number - 1)
      last = rest.index { |line| line.sub(%r{//.*}, "").match?(/[;{]/) }
      rest.first((last || 0) + 1).join
    end

    # +text+ without the comments that start at +numbers+. Where none does, nothing
    # is taken out.
    def self.without_comments(text, numbers)
      lines = text.lines
      numbers.select { |number| lines[number - 1]&.match?(%r{/\*[*!]|//[/!]}) }.each do |number|
        height = height(lines, number - 1)
        rest = lines[number - 1, height].join.gsub(COMMENT, "")
        lines.fill("", number - 1, height)
        lines[number - 1] = rest if rest.match?(/\S/)
      end
      lines.join
    end

    # Whether +declaration+ can be that of +name+.
    def self.declares?(declaration, name) = declaration.include?(name[/[^:]+\z/].to_s)
  end
end
