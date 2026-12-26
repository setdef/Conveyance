# frozen_string_literal: true

require "shellwords"

module Conveyance
  class CommandText < Data.define(:kinds, :form, :folder)
    def to_s = ["conveyance move", *kinds, "--as=#{form}", *place].join(" ")

    private def place = (folder == ".") ? [] : ["-C", Shellwords.escape(folder)]
  end
end
