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

    def folder? = false

    def arguments = @entries.map(&:folder)

    # RULE lets only `from` and `to` be in a kind.
    private def folders = Folders.new(**nodes.to_h { |node| [node.name.to_sym, node.arguments] })

    def nodes = @node.children&.then { |document| self.class.all(document) }.to_a

    def setting = [name, KindSettings.new(form: @entries.first&.value, folders:)]
  end
end
