# frozen_string_literal: true

module Moves
  # What Conveyance changes in a comment on purpose, each with the reason. Any other
  # difference is a finding.
  module Intended
    # The words that a conversion to Markdown leaves out.
    LEFT_OUT = {
      /^[\s#]*:?call-seq:/i => "RDoc prints what is below it in place of the method's name, and so does the code that it becomes.",
      %r{</?(?:b|em|i|tt|code|s|del|br)\s*/?>}i => "RDoc's own markup in the form of a tag. Markdown has marks for it.",
    }.freeze

    # The same in TomDoc alone.
    LEFT_OUT_OF_TOMDOC = {
      /^[\s#]*(?:Public|Internal|Deprecated):/ => "RDoc takes it for the section of its page that the method is in, and not for text.",
    }.freeze

    # What a comment that moves as it was written gets, in front of each line that
    # matches, after the `#`.
    ADDED = {
      /\A(?=.)/ => [" ", "The lines between =begin and =end get a `#` each, and a space, as people write them."],
      /\A (?=-{2,}$|\+\+$)/ => ["", "RDoc knows the marks of a hidden section only right after the `#`."],
    }.freeze

    # The lines of a comment that can go when a part of it stays, as a directive does.
    GONE_BESIDE_WHAT_STAYS = { /\A\s*\z/ => "A line with only a `#` between the two parts would be at the end of one." }.freeze

    def self.kept_words(text, tomdoc:) = (tomdoc ? LEFT_OUT.merge(LEFT_OUT_OF_TOMDOC) : LEFT_OUT).keys.reduce(text) { |left, words| left.gsub(words, " ") }

    # A line from between =begin and =end as it comes after the `#`.
    def self.block_line(line) = ADDED.reduce(line) { |changed, (start, (added, _reason))| changed.sub(start, added) }

    # +lines+ without those that can go beside a part that stays.
    def self.sure_lines(lines) = lines.grep_v(Regexp.union(GONE_BESIDE_WHAT_STAYS.keys))
  end
end
