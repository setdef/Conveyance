# frozen_string_literal: true

module Conveyance
  class Ruby
    class CodeFence < Data.define(:source)
      def parts = ::RDoc::Markdown.parse(source).parts

      def to_markdown(indent) = "#{indent.block(source)}\n"
    end
  end
end
