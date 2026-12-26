# frozen_string_literal: true

require "shellwords"

module Conveyance
  class CommandText < Data.define(:kinds, :form, :folder)
    def to_s = written("move")

    def init = written("init")

    private def written(command) = ["conveyance", command, *kinds, manner, place].compact.join(" ")

    private def manner = ("--as=#{form}" if form)

    private def place
      "-C #{Shellwords.escape(folder)}" unless folder == "."
    end
  end
end
