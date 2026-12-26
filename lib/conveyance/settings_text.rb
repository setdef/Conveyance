# frozen_string_literal: true

require "ferro/kdl"

module Conveyance
  class SettingsText < Data.define(:text)
    def nodes
      SettingsNode.all(Ferro::Kdl::KdlDocument.parse(text))
    rescue Ferro::Kdl::KdlError => error
      raise FileError.about(Settings::FILE, error.diagnostics.first.to_s)
    end
  end
end
