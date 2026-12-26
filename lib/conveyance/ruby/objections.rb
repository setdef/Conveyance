# frozen_string_literal: true

module Conveyance
  class Ruby
    class Objections
      TO_ANY_LINE = [
        Objection.new(HiddenLines::INCLUDE, "has an :include: line, which RDoc doesn't follow in a signature file. Write out the text it includes"),
        Objection.new(Notices::COPYRIGHT, "has a copyright notice in its comment. Put the notice in another comment, with a blank line below it"),
        Objection.new(Notices::SPLIT, "has a comment that an SPDX snippet starts or ends in. Move that mark out of the comment"),
      ].freeze

      RUN_ON = Objection.new(Directives::RUN_ON, "has text right below the reason for a directive, %<name>s, that may be more of the reason. Indent that text if it is, or put a line that is only # above it if it is documentation")

      TO_WHAT_WOULD_MOVE = [
        Objection.new(Directives::EDITOR, "has a line for an editor in its comment. Put that line in another comment above this one, with a blank line between them"),
        Objection.new(Directives::UNCLEAR, "has a line that looks like a directive for a tool, %<name>s. Put it below a line that is only #--, or if it is documentation, move this comment onto its declaration by hand"),
      ].freeze

      TORN_TYPE = "has a type for RBS that would read differently once the documentation is gone. Put the type below the documentation, under a line that is only #--"

      private_constant :TO_ANY_LINE, :RUN_ON, :TO_WHAT_WOULD_MOVE, :TORN_TYPE

      def initialize(parts, staying)
        @parts = parts
        @staying = staying
      end

      def to_a = to_lines + to_types

      private def to_lines
        found_in(@parts.text, TO_ANY_LINE) + found_in(@parts.printed, [RUN_ON]) + found_in(@parts.documentation, TO_WHAT_WOULD_MOVE)
      end

      private def found_in(text, objections) = objections.filter_map { |objection| objection.to(text) }

      private def to_types
        before = InlineTypes.new(comment: @parts.text)
        before.same?(InlineTypes.new(comment: @staying.join("\n"))) ? [] : [TORN_TYPE]
      end
    end
  end
end
