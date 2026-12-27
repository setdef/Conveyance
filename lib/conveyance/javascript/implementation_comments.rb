# frozen_string_literal: true

module Conveyance
  class JavaScript
    class ImplementationComments
      def initialize(subjects)
        @texts = {}
        subjects.each { |subject| add(subject.names, subject.comments.map(&:to_s)) }
      end

      def has?(names) = names.any? { |name| @texts.key?(name) }

      def texts(names) = names.flat_map { |name| @texts.fetch(name, []) }.uniq

      private def add(names, texts)
        names.each { |name| (@texts[name] ||= []).concat(texts) }
      end
    end
  end
end
