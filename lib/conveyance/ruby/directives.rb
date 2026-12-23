# frozen_string_literal: true

module Conveyance
  class Ruby
    module Directives
      TOOL = /^(?<margin>[ \t]*\#[ \t]*)(?:
        (?:rubocop|standard|steep|simplecov|typed|rbs_inline|(?:en)?coding|frozen_string_literal|warn_indent|shareable_constant_value):.*\n
        | (?:@rbs|Stryker[ ](?:disable|restore)|pym[ ]permit|noinspection)\b.*\n
        | SPDX-(?:[\w-]+:|Snippet).*\n (?:\k<margin>[ \t]+\S.*\n)* # A notice goes on in lines indented more.
      )/x

      INCLUDE = /^[ \t]*#*[ \t]*:include:.*\n/

      PRIVATE = /^[ \t]*\#*-{2,}\n (?:.*\n)*? (?:[ \t]*\#*\+\+\n | \z)/x

      HIDDEN = /
        #{PRIVATE}
        | ^(?<lead>[ \t]*\#*[ \t]*):?call-seq:.*\n (?:(?:[ \t]*\#*[ \t]*\n)* \k<lead>[ \t]+\S.*\n)*
        | ^[ \t]*\#*[ \t]*:[\w-]+:(?!:).*\n
        | ^[ \t]*\#:[ \t].*\n
      /x
    end
  end
end
