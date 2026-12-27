# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Documentation
      def initialize(things, names, comments)
        @things = things
        @names = names
        @known = comments.to_h { |comment| [comment.mark, comment] }
      end

      def entries = @things.to_h { |name, things| [name, Entry.new(place: place(name, things), text: about(name).text)] }

      def comments(name) = about(name).comments

      private def about(name) = Documented.new(@things.fetch(name), @known)

      private def place(name, things) = @names.places(name).first || things.filter_map(&:place).fetch(0)
    end
  end
end
