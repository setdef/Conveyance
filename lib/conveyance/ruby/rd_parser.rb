# frozen_string_literal: true

module Conveyance
  class Ruby
    class RdParser < ::RDoc::RD
      # What a line that is a comment to RD says.
      REMARK = /(?<=^#).+/

      private_constant :REMARK

      def self.parse(text)
        remarks = text.gsub(REMARK).map { |remark| remark.delete_prefix(" ") }
        super.tap { |document| document.parts << ::RDoc::Markup::Raw.new(HiddenNote.new(text: remarks.join("\n")).to_s) }
      end
    end
  end
end
