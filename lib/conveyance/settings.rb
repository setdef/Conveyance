# frozen_string_literal: true

module Conveyance
  class Settings < Data.define(:listed)
    FILE = ".config/conveyance/config.kdl"

    def self.parse(text)
      nodes = SettingsText.new(text:).nodes
      mistake = RULE.mistakes(nodes).first
      raise FileError.about(FILE, mistake) if mistake

      # RULE lets only kinds be in `move`.
      new(listed: nodes.flat_map(&:nodes).to_h { |kind| [kind.name, KindSettings.from(kind)] })
    end

    def kinds = listed.keys

    def of(kind) = listed.fetch(kind.label) { raise FileError.about(FILE, "nothing in it says to move #{kind.label}, such as #{kind.example}") }

    def to_s
      lines = listed.map { |name, kind| kind.line(name) }
      lines.one? ? "move { #{lines.first} }" : ["move {", *lines.map { |line| "    #{line}" }, "}"].join("\n")
    end
  end
end
