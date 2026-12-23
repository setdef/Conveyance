# frozen_string_literal: true

module Conveyance
  class Ruby
    module Directives
      # What RDoc prints, but is for another tool, or for a lawyer. A notice goes
      # on in the lines below that are indented more.
      TOOL = /^(?<margin>[ \t]*\#[ \t]*)(?:
        (?:rubocop|standard|steep|simplecov|typed|rbs_inline|(?:en)?coding|frozen_string_literal|warn_indent|shareable_constant_value):.*\n
        | (?:@rbs|Stryker[ ](?:disable|restore)|pym[ ]permit|noinspection)\b.*\n
        | SPDX-(?:[\w-]+:|Snippet).*\n (?:\k<margin>[ \t]+\S.*\n)*
      )/x

      # What makes RDoc read another file.
      INCLUDE = /^[ \t]*#*[ \t]*:include:.*\n/

      # What RDoc keeps to itself.
      PRIVATE = /^[ \t]*\#*-{2,}\n (?:.*\n)*? (?:[ \t]*\#*\+\+\n | \z)/x

      # That, and what RDoc follows.
      HIDDEN = /
        #{PRIVATE}
        | ^(?<lead>[ \t]*\#*[ \t]*):?call-seq:.*\n (?:(?:[ \t]*\#*[ \t]*\n)* \k<lead>[ \t]+\S.*\n)*
        | ^[ \t]*\#*[ \t]*:[\w-]+:(?!:).*\n
        | ^[ \t]*\#:[ \t].*\n
      /x
    end
  end
end
