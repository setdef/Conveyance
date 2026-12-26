# frozen_string_literal: true

module Conveyance
  class Kinds < Data.define(:all)
    def named(label) = all.find { |kind| kind.label == label } || raise(KeyError, "no kind #{label}")

    def only(labels)
      first, *others = labels
      raise Unready, "this project hasn't said what to move. Write it in #{Settings::FILE}, such as #{Settings::EXAMPLES}, or give it after the command: rdoc --as=markdown, or jsdoc" unless first
      raise Unready, "one run can't move #{labels.join(' and ')} together yet. Give one of them after the command" if others.any?

      named(first)
    end

    def layouts(labels) = Layouts.new(layouts: (labels.empty? ? all : labels.map { |label| named(label) }).map(&:layout))
  end
end
