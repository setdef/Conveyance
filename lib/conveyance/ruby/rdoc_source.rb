# frozen_string_literal: true

module Conveyance
  class Ruby
    module RdocSource
      def document_in(store)
        return unless loaded.for?(parser)

        top_level = store.add_file(file)
        parser.new(top_level, readable, store.options, ::RDoc::Stats.new(store, store.all_files.size)).scan
        # RDoc does this between two files. Without it, a `:nodoc:` or `:enddoc:` in
        # one file would keep what another says about the same class out.
        top_level.classes_or_modules.each { |documented| documented.done_documenting = false }
      end

      private def refuse(location, wrong)
        raise FileError.at(Place.new(file:, line: location.start_line), "not valid #{wrong}")
      end
    end
  end
end
