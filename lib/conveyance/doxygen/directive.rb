# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Directive < Part
      ROLES = {
        **%w[if ifdef ifndef].product(["open"]).to_h,
        **%w[else elif elifdef elifndef].product(["turn"]).to_h,
        "endif" => "close",
      }.freeze

      private_constant :ROLES

      def role = ROLES[text[/\w+/].to_s]

      def condition = Condition.new(text)

      def to_s
        # A comment above a macro is about the macro. What that stands for can be another
        # thing in each branch, so Doxygen doesn't get to know.
        "#{text[/\A\s*#\s*define\s+\w+/]}#{lines}"
      end
    end
  end
end
