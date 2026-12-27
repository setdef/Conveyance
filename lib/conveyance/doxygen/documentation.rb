# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Documentation
      def initialize(things, comments)
        @things = things
        @known = comments.to_h { |comment| [comment.mark, comment] }
      end

      def entries = @things.to_h { |name, things| [name, Entry.new(place: things.filter_map(&:place).fetch(0), text: about(name).text)] }

      def comments(name) = about(name).comments

      private def about(name) = Documented.new(@things.fetch(name), @known)
    end
  end
end
