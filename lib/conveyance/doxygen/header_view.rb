# frozen_string_literal: true

module Conveyance
  class Doxygen
    class HeaderView < Data.define(:records, :written, :home)
      def macro?(name) = records.macros.include?(name)

      def declaring(joined)
        name = joined.name
        Destination.new(name:, statements: written.at(joined.declared, name.word))
      end

      def without(name, text)
        place = written.mention(name.word) or return home.without(name)
        macro = Lookalike.new(ours: text, theirs: records.members.text_at(place)).macro
        macro ? Nowhere.between(name, place, macro) : Nowhere.unlike(name, place, home)
      end

      def opening(name)
        # No header opens a type or a file as a namespace, so a comment on one stays. That of a
        # type in a header is there already, and that of one in a source file is of no use
        # elsewhere.
        openings = written.like(Pattern.new(name).namespace, records.compounds.headers(name))
        NamespaceComment.new(name:, openings: home.nearest(openings)).destination
      end
    end
  end
end
