# frozen_string_literal: true

module Conveyance
  class Ruby
    module HiddenLines
      ONE_TYPE = /^[ \t]*\#:[ \t].*\n (?!#{Directives::MORE_TYPE})/x # RDoc leaves out the line of a type, but no more than one.

      INCLUDE = /^[ \t]*#*[ \t]*(?=:include:)/i
    end
  end
end
