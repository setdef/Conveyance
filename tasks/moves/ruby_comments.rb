# frozen_string_literal: true

require_relative "intended"

module Moves
  # How comments are written in Ruby and in RBS files, read from the text alone, so
  # that nothing here goes by what Conveyance or RDoc takes a comment for.
  module RubyComments
    LINE = /\A[ \t]*#/

    # The paths of signature files.
    SIGNATURES = /\.rbs\z/

    # How many lines the comment has that starts at +index+ of +lines+.
    def self.height(lines, index)
      rest = lines.drop(index)
      return (rest.index { |line| line.start_with?("=end") } || (rest.size - 1)) + 1 if rest.first.start_with?("=begin")

      # Behind code, a comment is the rest of its line.
      [rest.take_while { |line| line.match?(LINE) }.size, 1].max
    end

    # What each line of a comment says, without what marks it as one.
    def self.said(lines)
      return lines[1...-1].map { |line| Intended.block_line(line) } if lines.first&.start_with?("=begin")

      lines.map { |line| line.sub(/\A[^#]*#/, "") }
    end

    # The line that a comment on the declaration at +number+ goes above.
    def self.top(_lines, number) = number

    # The text of the declaration that starts on line +number+.
    def self.declaration(lines, number) = lines.fetch(number - 1)

    # +text+ without the comments that start at +numbers+. Where none does, nothing
    # is taken out.
    def self.without_comments(text, numbers)
      lines = text.lines
      numbers.select { |number| lines[number - 1]&.match?(/#|\A=begin/) }.each do |number|
        height = height(lines, number - 1)
        code = lines[number - 1][/\A[^#=]*[^#=\s][^#]*(?=#)/]
        lines.fill("", number - 1, height)
        lines[number - 1] = "#{code}\n" if code
      end
      lines.join
    end

    # Whether the declaration that starts on +line+ can be that of +name+.
    def self.declares?(line, name)
      last = name[/[^.#:]+\z/].to_s.delete_suffix("=")
      (last == "new") ? line.match?(/\b(?:new|initialize)\b/) : line.include?(last)
    end
  end
end
