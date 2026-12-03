# frozen_string_literal: true

require "ferro/usage_lib"

module Conveyance
  class Usage
    PATH = File.expand_path("../../conveyance.usage.kdl", __dir__)

    class Mistake < Error
    end

    Page = Data.define(:text)

    def self.load(path = PATH) = new(Ferro::UsageLib::Spec.parse_file(path))

    def initialize(spec)
      @spec = spec
    end

    def version = @spec.version

    def parse(argv)
      output = Ferro::UsageLib::Parser.new(@spec).explain([@spec.bin, *argv])
      builtin = output.tokens.flat_map(&:roles).grep(Ferro::UsageLib::Parse::TokenRole::Builtin).first
      return page(builtin, output.errors.first.message) if builtin

      output.errors.each { |error| raise Mistake, error.message }
      options(output.flags.to_h { |flag, value| [flag.name, value.to_s] })
    rescue Ferro::UsageLib::Miette::Error => e
      raise Mistake, e.message
    end

    private

    # usage-lib answers a help flag or a version flag as an error whose message is the page.
    def page(builtin, text)
      return Page.new(text) unless builtin.spelling == "--help"

      Page.new([text, ExitStatuses.new(@spec.exit_codes)].join("\n"))
    end

    def options(flags) = Options.new(check: flags.key?("check"), quiet: flags.key?("quiet"), project: flags["project"])
  end
end
