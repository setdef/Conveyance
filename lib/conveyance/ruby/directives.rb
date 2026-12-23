# frozen_string_literal: true

module Conveyance
  class Ruby
    module Directives
      # Each is all of its line, in the form its tool reads. A line that only
      # starts like one may be documentation.
      EXACT = %r{(?:
        (?:rubocop|standard)\s*:\s*(?:disable|enable|todo|push|pop|next)(?:-next)?(?:[ ,]+(?:all|[+-]?[A-Z][\w/]*))*(?:[ ]+--.*)?
        | simplecov\s*:\s*(?:disable|enable)(?:[ ,]+(?:line|branch|method))*(?:[ ]+[^\w\s].*)?
        | steep:ignore(?::start|:end)?(?:[ ,]+[A-Z][\w:]*)*
        | mutant:disable
        | stree-ignore
        | rbs_inline:[ ]*(?:enabled|disabled)
        | typed:[ ]*(?:ignore|false|true|strict|strong)
        | warn[_-]indent:[ ]*(?:true|false)
        | shareable[_-]constant[_-]value:[ ]*(?:none|literal|experimental_everything|experimental_copy)
        | (?:@rbs|Stryker[ ](?:disable|restore)|pym[ ]permit|noinspection)\b.*
      )[ \t]*$}x

      # A line indented more is an example to a reader, though a tool reads it.
      TOOL = /^(?<margin>[ \t]*\#[ \t]?)(?:
        #{EXACT}\n
        | SPDX-(?:[\w-]+:|Snippet).*\n (?:\k<margin>[ \t]+\S.*\n)* # A notice goes on in lines indented more.
      )/x

      # The comments and blank lines above a file's code, the only place where
      # Ruby reads a comment that MAGIC matches.
      TOP = /\A(?>[ \t]*(?:\#.*)?\n | =begin\b.*\n (?:.*\n)*? =end.*\n)*+/x

      MAGIC = /^[ \t]*\#[ \t]?(?:
        frozen[_-]string[_-]literal:[ \t]*"?(?:true|false)"?
        | -\*-(?=.*(?:frozen[_-]string[_-]literal|warn[_-]indent|shareable[_-]constant[_-]value):).*-\*-
      )[ \t]*\n/xi

      AT_THE_TOP = /#{TOOL}|#{MAGIC}/

      EDITOR = /^[ \t]*\#[ \t]*(?:-\*-.*-\*-|vim?:.*(?:=|\bset?\b))/

      # The words that nearly every tool has in its directives. Nobody writes a
      # list of all tools, so a line is told by its form.
      SWITCH = /(?:ignore|disable|enable|skip|allow|suppress)/i

      # Text can start with a link that has a colon in it.
      LINK = /(?:rdoc-ref|link|image|mailto|news|urn|data):/

      UNCLEAR = /^[ \t]*\#(?:
        [ \t]*(?=#{EXACT} | SPDX-(?:[\w-]+:|Snippet) | (?:rubocop|standard|simplecov)\s*:\s*#{SWITCH}\b)
        | [ \t]?(?=
          (?!#{LINK}|vim?:)[A-Za-z][\w-]*:[A-Za-z_]
          | [\w-]*[_-]#{SWITCH}[\w-]*(?:[ \t]*$|[:\[(])
          | [\w-]+:[ ]*#{SWITCH}(?:[ \t]*$|[\[(])
          | (?i:nosem|noqa|nosonar|nolint|nosec)
          | pragma:[ ]
          | i18n-tasks-use\b
          | @(?:!|(?:type|implements|dynamic)\b)
        )
        | .*(?=REUSE-Ignore(?:Start|End)\b) # The REUSE tool finds these anywhere in a line.
      )(?<name>[\w@!-]+(?::[\w-]+)*)/x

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
