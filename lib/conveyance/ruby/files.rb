# frozen_string_literal: true

module Conveyance
  class Ruby
    class Files
      def initialize(sources)
        texts = sources.to_h
        @options = Settings.new(yaml: texts.delete(OPTIONS).to_s).to_options
        signatures, implementation = texts.partition { |file, _text| file.end_with?(".rbs") }
        @signatures = signatures.map { |file, text| RbsText.new(file:, text:) }
        @implementation = implementation.to_h { |file, text| [file, RubyText.new(file, text)] }
      end

      def declarations
        declarations = [] #: Array[Declaration]
        FileError.gather(@signatures) { |text| declarations.concat(text.declarations) }
        declarations
      end

      def comments
        documentation = Documentation.new(@options, @implementation.values)
        documentation.subjects.flat_map { |subject| subject.doc_comments(@implementation) }.reject(&:header?)
      end

      def documentation = Documentation.new(@options, @implementation.values + @signatures)
    end
  end
end
