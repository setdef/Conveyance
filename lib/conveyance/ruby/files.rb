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
        found = Documentation.new(@options, implementation.values).comments.map do |comment, names|
          file = comment.location.relative_name
          DocComment.new(names:, comment:, block: implementation.fetch(file).block_at(comment.line), manner: @manner, homes: folders.homes(file))
        end
        found.reject(&:header?)
      end

      def entries = Documentation.new(@options, @texts.to_a).entries { |subject| @texts.said_of(subject, @manner) }
    end
  end
end
