# frozen_string_literal: true

module Conveyance
  class Ruby
    module HiddenLines
      ONE_TYPE = /^[ \t]*\#:[ \t].*\n (?!#{Directives::MORE_TYPE})/x # RDoc leaves out the line of a type, but no more than one.

      INCLUDE = /^[ \t]*#*[ \t]*(?=:include:)/i

      PRIVATE = /^[ \t]*\#*-{2,}\n (?:.*\n)*? (?:[ \t]*\#*\+\+\n | \z)/x

      HIDDEN = /
        #{PRIVATE}
        | ^(?<lead>[ \t]*\#*[ \t]*):?call-seq:.*\n (?:(?:[ \t]*\#*[ \t]*\n)* \k<lead>[ \t]+\S.*\n)*
        | ^[ \t]*\#*[ \t]*:[\w-]+:(?!:).*\n
        | #{ONE_TYPE}
      /x
    end
  end
end
