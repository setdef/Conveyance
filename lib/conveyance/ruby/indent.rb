# frozen_string_literal: true

module Conveyance
  class Ruby
    class Indent < Data.define(:mark, :margin)
      def block(lines) = "#{mark}#{lines.gsub(/\n(?=.)/, "\n#{margin}")}"

      def hang = " " * mark[/.*\z/].to_s.size
    end
  end
end
