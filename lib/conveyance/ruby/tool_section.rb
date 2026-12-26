# frozen_string_literal: true

module Conveyance
  class Ruby
    module ToolSection
      LINES = /
        [ \t]*\#[ \t]*\n
        | [ \t]*\#:.*\n (?:#{Directives::MORE_TYPE}|(?:[ \t]*\#[ \t]*\n)* #{Directives::DEEPER})*
        | #{Directives::TOOL}
        | (?:#{Directives::UNCLEAR}|#{Directives::EDITOR}).*\n #{Directives::DEEPER}*
      /x

      ALL = /^[ \t]*\#*-{2,}\n (?>#{LINES})*+ (?:[ \t]*\#*\+\+\n | \z) | #{HiddenLines::ONE_TYPE}/x
    end
  end
end
