# frozen_string_literal: true

module Conveyance
  class Ruby
    class CodeFence < Data.define(:source)
      def parts = ::RDoc::Markdown.parse(source).parts

      def to_markdown(mark:, margin:) = "#{mark}#{source.gsub(/\n(?=.)/, "\n#{margin}")}\n"
    end
  end
end
