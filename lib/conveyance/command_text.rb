# frozen_string_literal: true

require "shellwords"

module Conveyance
  class CommandText < Data.define(:folder)
    def to_s = (folder == ".") ? "conveyance" : "conveyance -C #{Shellwords.escape(folder)}"
  end
end
