# frozen_string_literal: true

module Conveyance
  class Ruby
    class Documentation
      attr_reader :subjects

      def initialize(options, texts)
        store = ::RDoc::Store.new(options)
        texts.each { |text| text.document_in(store) }
        store.complete(options.visibility)
        # RDoc documents a class again, comments and all, under each of its aliases.
        @subjects = store.all_classes_and_modules.reject(&:is_alias_for).flat_map { |object| Namespace.new(object).subjects }
      end

      def entries(&seen)
        subjects.group_by(&:name).transform_values { |named| named.map { |subject| subject.entry(&seen) }.reduce(:+) }
      end
    end
  end
end
