# frozen_string_literal: true

module Conveyance
  class Kinds < Data.define(:all)
    def named(label) = all.find { |kind| kind.label == label } || raise(KeyError, "no kind #{label}")

    def only(labels)
      kinds = among(labels)
      raise Unready, "one run can't move #{kinds.map(&:label).join(' and ')} together yet. Give one of them after the command" if kinds.size > 1

      kinds.fetch(0)
    end

    def layouts(labels) = Layouts.new(layouts: among(labels).map(&:layout))

    private def among(labels) = labels.empty? ? all : labels.map { |label| named(label) }
  end
end
