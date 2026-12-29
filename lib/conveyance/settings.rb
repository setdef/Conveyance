# frozen_string_literal: true

module Conveyance
  class Settings < Data.define(:listed, :left)
    FILE = ".config/conveyance/config.kdl"

    def self.parse(text)
      nodes = SettingsText.new(text:).nodes
      mistake = RULE.mistakes(nodes).first
      raise FileError.about(FILE, mistake) if mistake

      said = nodes.to_h { |node| [node.name, node] }
      new(listed: said["move"]&.nodes.to_a.to_h { |kind| [kind.name, KindSettings.from(kind)] }, left: said["leave"]&.folders.to_a)
    end

    def kinds = listed.keys

    def of(kind) = listed.fetch(kind.label) { raise FileError.about(FILE, "nothing in it says to move #{kind.label}, such as #{MoveBlock.example(kind)}") }
  end
end
