# frozen_string_literal: true

module Conveyance
  class AttachedValues
    def initialize(flags)
      # A cluster of short flags whose last one takes a value.
      valued, bare = flags.partition(&:arg).map { |kind| kind.flat_map(&:short).join }
      @cluster = /\A-(?<bare>[#{bare}]*)(?<valued>[#{valued}])(?<value>.*)\z/m
    end

    def delimit(word)
      # usage-lib 7.6.0 reads a flag's letter in an attached value as that flag,
      # so `-Chooks` asks for the help. After a `=`, it reads the value as it is.
      # It also refuses the command in `-qC gems/shop move`, and takes it after
      # `-q -C gems/shop`.
      return [word] unless word.valid_encoding?

      bare, valued, value = word.match(@cluster)&.captures
      return [word] unless value

      ["-#{bare}", "-#{valued}#{'=' unless value.empty?}#{value.delete_prefix('=')}"].reject { |flag| flag == "-" }
    end
  end
end
