# frozen_string_literal: true

module Conveyance
  class Ruby
    class RdocDirectives
      CALLS = "call-seq"

      private_constant :CALLS

      def initialize(text)
        @search = DirectiveSearch.new(text.gsub(/^#+/, ""))
        @calls, @others = @search.found.partition { |directive| directive.name == CALLS }
      end

      def any? = @search.any?

      def calls = @calls.map(&:parameter).join("\n\n")

      def to_a = @others.map(&:to_s)
    end
  end
end
