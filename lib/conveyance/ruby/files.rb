# frozen_string_literal: true

module Conveyance
  class Ruby
    class Files
      def initialize(sources)
        texts = sources.to_h
        @options = Settings.new(yaml: texts.fetch(OPTIONS, "")).to_options
        @documented = DocumentedFiles.new(texts, @options.exclude)
        @implementation = @documented.ending_in(".rb").to_h { |file, text| [file, RubyText.new(file, text)] }
        @signatures = Signatures.new(texts: @documented.ending_in(".rbs").map { |file, text| RbsText.new(file:, text:) })
      end

      def left_out = @documented.left_out

      def declarations = @signatures.declarations

      def comments
        documentation = Documentation.new(@options, @implementation.values)
        documentation.subjects.flat_map { |subject| subject.doc_comments(@implementation) }.reject(&:header?)
      end

      def documentation = Documentation.new(@options, @implementation.values + @signatures.texts)
    end
  end
end
