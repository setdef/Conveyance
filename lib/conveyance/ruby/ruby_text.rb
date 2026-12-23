# frozen_string_literal: true

module Conveyance
  class Ruby
    class RubyText < Data.define(:text)
      def comment_at(line)
        following = text.lines.drop(line - 1)
        return following.take_while { |below| below.lstrip.start_with?("#") } unless following.fetch(0).start_with?("=begin")

        following.slice_after { |below| below.start_with?("=end") }.to_a.fetch(0)
      end
    end
  end
end
