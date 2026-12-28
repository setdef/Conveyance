# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Directive < Gap
      ROLES = {
        **%w[if ifdef ifndef].product(["open"]).to_h,
        **%w[else elif elifdef elifndef].product(["turn"]).to_h,
        "endif" => "close",
      }.freeze

      private_constant :ROLES

      def role = ROLES[name]

      def include_line? = %w[include include_next].include?(name)

      def macro = text[/\A\s*#\s*define\s+(\w+)/, 1]

      def condition = Condition.new(text)

      def to_s
        # A comment above a macro is about the macro. What that stands for can be another
        # thing in each branch, so Doxygen doesn't get to know. Where one branch declares a
        # function and another has a macro in its place, Doxygen would lose the function if
        # the two had one name.
        definition = text[/\A\s*#\s*define\s+\w+/]
        "#{"#{definition}_as_macro" if definition}#{lines}"
      end

      private def name = text[/\w+/].to_s
    end
  end
end
