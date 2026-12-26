# frozen_string_literal: true

module Conveyance
  class Ruby
    class RdTable < Data.define(:source)
      def to_s
        source.gsub(/.+/) do |row|
          paragraphs = ::RDoc::RD.parse(row).parts #: Array[::RDoc::Markup::Paragraph]
          paragraphs.map(&:text).join
        end
      end
    end
  end
end
