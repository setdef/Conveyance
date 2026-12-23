# frozen_string_literal: true

module Conveyance
  class Ruby
    module RdocSource
      def document_in(store)
        parser.new(store.add_file(file), readable, store.options, ::RDoc::Stats.new(store, store.all_files.size)).scan
      end
    end
  end
end
