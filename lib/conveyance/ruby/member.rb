# frozen_string_literal: true

module Conveyance
  class Ruby
    class Member < Subject
      def file = @object.file.relative_name

      private def attached
        comment = @object.comment
        return [] unless comment.is_a?(::RDoc::Comment)

        # RDoc leaves out the line of a TomDoc comment that has a signature.
        comment.line ||= @object.line.to_i
        [comment]
      end

      private def scope = @object.parent.full_name
    end
  end
end
