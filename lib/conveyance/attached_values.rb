# frozen_string_literal: true

module Conveyance
  class AttachedValues
    def initialize(flags)
      # A cluster of short flags, up to one whose value is in the same word.
      valued, bare = flags.partition(&:arg).map { |kind| kind.flat_map(&:short).join }
      @attached = /\A-[#{bare}]*[#{valued}](?=[^=])/
    end

    def delimit(word)
      # usage-lib 7.6.0 reads a flag's letter in an attached value as that flag,
      # so `-Chooks` asks for the help. After a `=`, it reads the value as it is.
      return word unless word.valid_encoding?

      _, flags, value = word.partition(@attached)
      flags.empty? ? word : "#{flags}=#{value}"
    end
  end
end
