# frozen_string_literal: true

module Moves
  # Makes comments in forms that nobody thought of: each kind of block that RDoc's
  # markup, Markdown, TomDoc, and RD have, one after the other and in each other, with
  # any indentation, and now and then a stray character. One +random+ makes the same
  # comments each time. Each word is there once in all of them, so that a word that a
  # move loses can't pass for another.
  class MadeUpComment
    # Text with markup in it, where each % is a word.
    INLINE = <<~'TEXTS'.lines(chomp: true).push(*["%"] * 8).freeze
      *%*
      _%_
      +%+
      `%`
      ``%``
      **%**
      ~~%~~
      %*%*%
      \%
      #%
      %::W%
      %--%
      "%"
      &%;
      <%>
      <!-- % -->
      <b>% %</b>
      <em>%</em>
      <tt>% %</tt>
      <s>%</s>
      <code>%</code>
      %[https://%.example]
      {% %}[https://%.example/%]
      [%](%)
      [^%]
      https://%.example/%_%
      %(%, *%)
      A. %
      b. %
    TEXTS

    # Marks of an item of a list.
    MARKS = ["* ", "- ", "+ ", "1. ", "12. ", "a. ", "B. ", "[%] ", "%:: ", "% %:: ", "[%]", "%::"].freeze

    # RDoc's directives that are about the comment and not about the code below it.
    DIRECTIVES = %w[call-seq category yields args section title main include method attr].freeze

    TAGS = ["@param", "@return", "@example", "@note", "@see", "@abstract", "TODO:", "Returns", "Raises", "Examples", "Public:", "Note:"].freeze

    # What can start and end a hidden section, right after the first `#`.
    HIDING = [%w[-- #-- --- ##--], %w[++ #++]].freeze

    STRAY = %w[* _ + ` < > \\ [ ] { } # = - : | ~ ! & ' " ( ) . , / @ $ ^ % é —].freeze

    OTHERS = %i[heading verbatim rule quotation fence table directive calls tag markdown_quotation].freeze

    # The blocks of a comment, each as often as it is likely.
    BLOCKS = [*[:paragraph] * 5, *[:list] * 7, *[:hidden] * 2, *OTHERS].freeze

    # How deep a list can be in others.
    DEPTH = 3

    # What starts a line that is to stand right after the first `#`.
    MARK = "\0"

    def initialize(random)
      @random = random
      @words = 0
    end

    # A comment with +margin+ in front of each line.
    def lines(margin)
      written = Array.new(rand(1..4)) { [*block, *([""] if chance(2, 3))] }.flatten.map { |line| strayed(line) }
      written.pop while written.last == ""
      return written.map { |line| "#{line}\n" }.unshift("=begin\n").push("=end\n") if chance(1, 12) && written.none? { |line| line.start_with?(MARK, "=begin", "=end") }

      mark = pick(["# ", "# ", "# ", "#", "#  "])
      opening = chance(1, 4) ? ["##"] : []
      [*opening, *written.map { |line| commented(line, mark) }].map { |line| "#{margin}#{line}\n" }
    end

    private def commented(line, mark)
      return "##{line.delete_prefix(MARK)}" if line.start_with?(MARK)

      line.empty? ? "#" : "#{mark}#{line}".rstrip
    end

    private def rand(range) = @random.rand(range)

    private def pick(list) = list.fetch(@random.rand(list.size))

    private def chance(times, out_of) = @random.rand(out_of) < times

    private def word = "w#{@words += 1}x"

    private def filled(form) = form.gsub("%") { word }

    private def text(count = rand(1..5)) = Array.new(count) { filled(pick(INLINE)) }.join(pick([" ", " ", " ", "  "]))

    private def texts(range = 1..3) = Array.new(rand(range)) { text }

    private def indented(lines, by) = lines.map { |line| (line.empty? || line.start_with?(MARK)) ? line : "#{' ' * by}#{line}" }

    private def strayed(line)
      (line.start_with?(MARK) || !chance(1, 12)) ? line : line.dup.insert(rand(0..(line.size)), pick(STRAY))
    end

    private def block(depth = 0)
      name = pick(BLOCKS)
      (name == :list) ? list(depth) : __send__(name)
    end

    private def paragraph = texts

    private def heading = ["#{pick(['=', '#']) * rand(1..8)} #{text(2)}"]

    private def verbatim = indented(texts, 2)

    private def rule = [pick(%w[--- ---- *** === ___ =======])]

    private def quotation = [">>>", *indented(texts, 2)]

    private def markdown_quotation = ["> #{text}"]

    private def tag = ["#{pick(TAGS)} #{text}", *(["  #{text}"] if chance(1, 2))]

    private def fence
      fence = pick(%w[``` ~~~ ````])
      ["#{fence}#{pick(['', 'ruby'])}", *texts, fence]
    end

    private def table = ["| #{text(1)} | #{text(1)} |", "|---|:--|", "| #{text(1)} | #{text(1)} |"]

    private def hidden
      from, to = HIDING.map { |marks| "#{MARK}#{pick(marks)}" }
      [from, *texts, *([to] if chance(2, 3))]
    end

    private def directive = [":#{pick(DIRECTIVES)}: #{text(1)}"]

    private def calls = [":call-seq:", *indented(texts, 2)]

    private def list(depth) = Array.new(rand(1..3)) { item(depth) }.flatten

    private def item(depth)
      mark = filled(pick(MARKS))
      first, *others = (depth < DEPTH && chance(1, 3)) ? block(depth + 1) : [text]
      return [mark + word, first, *others] if first.start_with?(MARK)

      below = (depth < DEPTH && chance(1, 4)) ? [*pick([[], [""]]), *indented(block(depth + 1), pick([mark.size, 2, 4]))] : []
      [mark + first, *indented(others, pick([mark.size, mark.size, 0, 2, 4])), *below]
    end
  end
end
