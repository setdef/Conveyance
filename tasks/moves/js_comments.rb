# frozen_string_literal: true

module Moves
  # How JSDoc comments are written, read from the text alone, so that nothing here
  # goes by what Conveyance or TypeScript takes a comment for.
  module JsComments
    COMMENT = %r{/\*\*(?!/).*?\*/}m

    # The paths of signature files.
    SIGNATURES = /\.d\.[cm]?ts\z/

    # What a tool reads as being about the next line, so that nothing may come
    # between the two.
    ABOUT_NEXT_LINE = %r{\A\s*/[/*]\s*(?:@ts-(?:ignore|expect-error)|[\w-]+-disable-next-line)\b}

    # How many lines the comment has that starts at +index+ of +lines+.
    def self.height(lines, index) = (lines.drop(index).index { |line| line.include?("*/") } || 0) + 1

    # What each line of a comment says. It gets the margin of its declaration, so the
    # margin doesn't count, and neither does code behind the comment.
    def self.said(lines) = lines.join.scan(COMMENT).flat_map(&:lines).map { |line| "#{line.strip}\n" }

    # The line that a comment on the declaration at +number+ goes above.
    def self.top(lines, number)
      number -= 1 while number > 1 && lines[number - 2].match?(ABOUT_NEXT_LINE)
      number
    end

    # The text of the declaration that starts on line +number+.
    def self.declaration(lines, number) = lines.fetch(number - 1)

    # +text+ without the comments that start at +numbers+. Where none does, nothing
    # is taken out.
    def self.without_comments(text, numbers)
      lines = text.lines
      numbers.select { |number| lines[number - 1]&.include?("/**") }.each do |number|
        height = height(lines, number - 1)
        rest = lines[number - 1, height].join.sub(COMMENT, "")
        lines.fill("", number - 1, height)
        lines[number - 1] = rest if rest.match?(/\S/)
      end
      lines.join
    end

    # Names say too little here, since a module can export something by any name.
    def self.declares?(_line, _name) = true
  end
end
