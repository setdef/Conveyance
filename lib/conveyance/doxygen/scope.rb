# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Scope < Data.define(:kind, :name, :source)
      TYPES = %w[class struct union interface].freeze

      private_constant :TYPES

      def type? = TYPES.include?(kind)

      def namespace? = kind == "namespace"

      def local? = name.include?("anonymous_namespace{") || (type? && !source.nil?)

      def to_s = (type? || namespace?) ? "#{name}::" : ""
    end
  end
end
