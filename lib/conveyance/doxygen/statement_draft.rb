# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StatementDraft
      def initialize(site)
        @site = site
        @code = TightCode.new(text: "")
      end

      def add(text)
        @code += text
      end

      def apart? = @code.apart?

      def ended_by(span) = Statement.new(@site, @code, Ending.new(place: span.place, before: span.before, text: span.text, after: span.after))
    end
  end
end
