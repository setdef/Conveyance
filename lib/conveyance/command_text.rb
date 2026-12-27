# frozen_string_literal: true

require "shellwords"

module Conveyance
  class CommandText < Data.define(:kinds, :forms, :folder, :paths)
    def to_s = written("move")

    def init = written("init")

    private def written(command) = ["conveyance", command, *kinds, *manner, place, *only].compact.join(" ")

    private def manner = forms.values.map { |form| "--as=#{form}" }

    private def place
      "-C #{Shellwords.escape(folder)}" unless folder == "."
    end

    # Last, since it takes every word up to the next flag.
    private def only
      ["--only", paths.shelljoin] if paths.any?
    end
  end
end
