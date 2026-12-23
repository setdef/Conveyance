# frozen_string_literal: true

module Conveyance
  class Ruby
    module Directives
      RUBOCOP = %r{(?:rubocop|standard)\s*:\s*(?:disable|enable|todo|push|pop|next)(?:-next)?(?:[ ,]+(?:all|[+-]?[A-Z][\w/]*))*}

      SIMPLECOV = /simplecov\s*:\s*(?:disable|enable)(?:[ ,]+(?:line|branch|method))*/

      PLAIN = /(?:
        #{RUBOCOP}
        | #{SIMPLECOV}
        | steep:ignore(?::start|:end)?(?:[ ,]+[A-Z][\w:]*)*
        | mutant:disable
        | stree-ignore
        | rbs_inline:[ ]*(?:enabled|disabled)
        | typed:[ ]*(?:ignore|false|true|strict|strong)
        | warn[_-]indent:[ ]*(?:true|false)
        | shareable[_-]constant[_-]value:[ ]*(?:none|literal|experimental_everything|experimental_copy)
      )/x

      EXPLAINED = /(?:
        #{RUBOCOP}[ ]+--.*
        | (?:#{SIMPLECOV}|mutant:disable)[ ]+[^\w\s].*
        | (?:Stryker[ ](?:disable|restore)|pym[ ]permit|noinspection)\b.*
      )/x

      ANNOTATION = /@rbs\b.*/

      EXACT = /(?:#{PLAIN}|#{EXPLAINED}|#{ANNOTATION})[ \t]*$/

      DEEPER = /[ \t]*\#(?:[ ][ \t]|\t)[ \t]*\S.*\n/x

      MORE_TYPE = /(?:#{DEEPER}|(?:[ \t]*\#[ \t]*\n)*[ \t]*\#[ ]?\|.*\n)/x

      TOOL = /^(?:
        (?<margin>[ \t]*\#[ \t]?)(?:
          #{EXPLAINED}\n #{DEEPER}*
          | #{ANNOTATION}\n (?:(?:[ \t]*\#[ \t]*\n)* #{DEEPER})*
          | #{PLAIN}[ \t]*\n
          | SPDX-(?:[\w-]+:|Snippet).*\n (?:\k<margin>[ \t]+\S.*\n)* # A notice goes on in lines indented more.
        )
        | [ \t]*\#:(?:[ \t].*)?\n #{MORE_TYPE}+
      )/x

      RUN_ON = /^[ \t]*\#[ \t]?(?=#{EXPLAINED}\n)(?<name>[\w-]+(?:\s*:\s*[\w-]+)?).*\n #{DEEPER}* (?<![.!?]\n)(?!#{TOOL})[ \t]*\#[ \t]?[^\s#]/x

      TOP = /\A(?>[ \t]*(?:\#.*)?\n | =begin\b.*\n (?:.*\n)*? =end.*\n)*+/x

      MAGIC = /^[ \t]*\#[ \t]?(?:
        frozen[_-]string[_-]literal:[ \t]*"?(?:true|false)"?
        | -\*-(?=.*(?:frozen[_-]string[_-]literal|warn[_-]indent|shareable[_-]constant[_-]value):).*-\*-
      )[ \t]*\n/xi

      AT_THE_TOP = /#{TOOL}|#{MAGIC}/

      EDITOR = /^[ \t]*\#[ \t]*(?:-\*-.*-\*-|vim?:.*(?:=|\bset?\b)|ex:[ \t]*set?\b|Local Variables:)/

      SWITCH = /(?:ignore|disable|enable|skip|allow|suppress)/i

      LINK = /(?:rdoc-ref|link|image|mailto|news|urn|data):/

      FORM = %r{
        (?!#{LINK}|vim?:)@?[A-Za-z][\w-]*:[A-Za-z_\[]                 # brakeman:ignore, @formatter:off
        | @[\w-]*[_-]#{SWITCH}                                       # @sg-ignore, with a reason or without
        | [\w-]*[_-]#{SWITCH}[\w-]*(?:[ \t]*$|[:\[(])               # prettier-ignore
        | [\w-]+:[ ]*(?:#{SWITCH}|noqa|off|on)(?:[ \t]*$|[\[(])     # ruff: noqa
        | [\w-]+[ ]#{SWITCH}[=-]\w                                  # shellcheck disable=SC1091
        | [a-z][\w-]*(?:::[\w.-]+)?\[(?!\w+:)[^\]\s]*\][ \t]*$      # lgtm[rb/sql-injection], tag::pay[]
        | \[(?:START|END)[ ]
        | (?:region[ ]+[A-Z] | endregion\b)
        | (?:nocov|lgtm)[ \t]*$
        | (?i:noqa|nosonar|nolint|nosec)
        | pragma:[ ]
        | i18n-tasks-use\b
        | @(?:!|(?:type|implements|dynamic)\b|requires_ancestor:)
        | @(?:override|overridable|abstract|interface|final|sealed)(?:\(.*\))?[ \t]*$ # Sorbet reads these.
      }x

      ANYWHERE = /(?:REUSE-Ignore(?:Start|End)\b|(?<!\S)mutant:disable(?!\S)|@sg-ignore|\bnosem|:reek:\w)/i

      UNCLEAR = /^[ \t]*\#(?:
        [ \t]*(?=#{EXACT} | SPDX-(?:[\w-]+:|Snippet) | (?:rubocop|standard|simplecov)\s*:\s*#{SWITCH}\b)
        | [ \t]?(?=#{FORM})
        | .*(?=#{ANYWHERE})
      )(?<name>[:\[]?[\w@!-]+(?::[\w-]+)*)/x

      COPYRIGHT = /^[ \t]*#*[^\w\n#©]*(?:©|\(c\) ?\d|(?i:copyright)\b[^\w\n]*(?:[A-Z\d©]|\(c\)))/

      SPLIT = /^[^\w\n]*(?!SPDX-)\w.*\n(?:.*\n)*?[^\w\n]*SPDX-Snippet(?:Begin|End)\b/

      INCLUDE = /^[ \t]*#*[ \t]*:include:.*\n/

      PRIVATE = /^[ \t]*\#*-{2,}\n (?:.*\n)*? (?:[ \t]*\#*\+\+\n | \z)/x

      HIDDEN = /
        #{PRIVATE}
        | ^(?<lead>[ \t]*\#*[ \t]*):?call-seq:.*\n (?:(?:[ \t]*\#*[ \t]*\n)* \k<lead>[ \t]+\S.*\n)*
        | ^[ \t]*\#*[ \t]*:[\w-]+:(?!:).*\n
        | ^[ \t]*\#:[ \t].*\n (?!#{MORE_TYPE}) # RDoc leaves out the line of a type, but no more than one.
      /x
    end
  end
end
