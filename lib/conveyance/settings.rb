# frozen_string_literal: true

module Conveyance
  class Settings < Data.define(:listed, :left)
    FILE = ".config/conveyance/config.kdl"

    def self.parse(text)
      nodes = SettingsText.new(text:).nodes
      mistake = RULE.mistakes(nodes).first
      raise FileError.about(FILE, mistake) if mistake

      # RULE lets only `move` have nodes, which are kinds, and only `leave` have
      # folders.
      new(listed: nodes.flat_map(&:nodes).to_h { |kind| [kind.name, KindSettings.from(kind)] }, left: nodes.flat_map(&:folders))
    end

    def kinds = listed.keys

    def of(kind) = listed.fetch(kind.label) { raise FileError.about(FILE, "nothing in it says to move #{kind.label}, such as #{kind.example}") }
  end
end
