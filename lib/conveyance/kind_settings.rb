# frozen_string_literal: true

module Conveyance
  class KindSettings < Data.define(:form, :folders)
    def self.from(kind)
      # Settings::RULE lets only `from` and `to` be in a kind.
      folders = kind.nodes.to_h { |node| [node.name.to_sym, node.folders] }
      new(form: kind.form, folders: Folders.new(**folders))
    end

    def initialize(form: nil, folders: Folders.new) = super

    def language(kind, root, form:) = kind.language(form || self.form, root, folders)

    def line(name) = [name, form].compact.join(" as=")
  end
end
