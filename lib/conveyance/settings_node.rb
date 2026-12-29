# frozen_string_literal: true

module Conveyance
  class SettingsNode
    def self.all(document) = document.nodes.map { |node| new(node) }

    def initialize(node)
      @node = node
      @entries = node.entries.map { |entry| SettingsEntry.of(entry) }
    end

    def name = "#{@node.ty&.then { |type| "(#{type.value})" }}#{@node.name.value}"

    def to_s = name

    def words = @entries + nodes

    def folder = nil

    def nodes = @node.children&.then { |document| self.class.all(document) }.to_a

    def property(name) = @entries.grep(SettingsProperty).find { |property| property.name == name }&.value

    def folders = @entries.filter_map(&:folder)
  end
end
