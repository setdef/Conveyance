# frozen_string_literal: true

module Conveyance
  class Kinds < Data.define(:all)
    def named(label) = all.find { |kind| kind.label == label } || raise(KeyError, "no kind #{label}")

    def chosen(labels)
      raise Unready, "this project hasn't said what to move. Run conveyance init, or give it after the command: rdoc --as=markdown, jsdoc, or doxygen" if labels.empty?

      # The order is that of `all`, so a run is the same in whatever order it gets them.
      all & labels.map { |label| named(label) }
    end

    def layouts(labels)
      return [Layouts.new(layouts: all.map(&:layout))] if labels.empty?

      chosen(labels).map { |kind| Layouts.new(layouts: [kind.layout]) }
    end
  end
end
