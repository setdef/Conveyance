# frozen_string_literal: true

module Conveyance
  class Ruby
    class Files
      def initialize(sources, manner)
        texts = sources.to_h
        @manner = manner
        @options = Settings.new(yaml: texts.fetch(OPTIONS, "")).to_options
        @documented = DocumentedFiles.new(texts, @options.exclude)
        @texts = Texts.of(@documented)
      end

      def left_out = @documented.left_out

      def declarations = @texts.declarations

      def comments(folders)
        implementation = @texts.implementation
        Documentation.new(@options, implementation.values).subjects.flat_map { |subject| subject.doc_comments(implementation, @manner, folders) }.reject(&:header?)
      end

      def entries = Documentation.new(@options, @texts.to_a).entries { |subject| @texts.said_of(subject, @manner) }
    end
  end
end
