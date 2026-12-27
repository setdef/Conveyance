# frozen_string_literal: true

module Conveyance
  class Ruby
    class Texts < Data.define(:implementation, :signatures)
      def self.of(documented)
        new(
          implementation: documented.ending_in(".rb") { |file, text| RubyText.new(file, text) },
          signatures: documented.ending_in(".rbs") { |file, text| RbsText.new(file:, text:) }
        )
      end

      def to_a = all.values

      def declarations
        declarations = [] #: Array[Declaration]
        FileError.gather(to_a) { |text| text.read_into(declarations) }
        declarations
      end

      def said_of(subject, manner)
        # RDoc prints the comments in Ruby files first, so once a move has stopped, those
        # on one class are in another order than before it and after it.
        subject.comments.map { |comment| all.fetch(comment.location.relative_name).words(comment, manner) }.sort.join
      end

      private def all = implementation.merge(signatures)
    end
  end
end
