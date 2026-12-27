# frozen_string_literal: true

require_relative "test_helper"
require "conveyance/ruby/tools"

# What a reader sees of a comment on RDoc's page, to compare a comment with the
# Markdown for it.
module RDocPage
  # How RDoc's HTML differs for two comments that read the same.
  ALIKE = { " </dt>" => "</dt>", "<br> " => "<br>", "note-list" => "label-list", "\u2018" => "'", "\u2019" => "'", "\u201c" => '"', "\u201d" => '"', "\u2013" => "--", "\u2014" => "---", "\u2026" => "...", "\u00a9" => "(c)", "\u00ae" => "(r)" }.freeze

  def comment(text, format) = RDoc::Comment.new(text).tap { |comment| comment.format = format }

  def parse(text, format) = comment(text, format).parse

  # The page as RDoc would have it if it read a fence and a table in every markup,
  # which it does only in Markdown.
  def parse_with_blocks(text, format)
    return parse(text, format) if format == "markdown"

    Conveyance::Ruby::BlockParser.new(format:).parse(text).tap do |document|
      Conveyance::Ruby::Container.all_in(document.parts).each do |container|
        container.parts.replace(container.parts.flat_map { |part| part.is_a?(RDoc::Markup::Paragraph) ? Conveyance::Ruby::BlockMark.pieces(part.text).flat_map(&:parts) : [part] })
      end
    end
  end

  def html(document)
    # A browser shows all white space but that in code as one space.
    seen = document.accept(RDoc::Markup::ToHtml.new).gsub(%r{(<pre.*?</pre>)|\s+}m) { $1 || " " }
    seen.gsub(Regexp.union(ALIKE.keys), ALIKE).strip
  end
end
