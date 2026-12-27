# frozen_string_literal: true

require "shellwords"

module Conveyance
  class CommandText < Data.define(:kinds, :forms, :folder, :paths)
    def init = ["conveyance", "init", *kinds, *manner, place].compact.join(" ")

    private def manner = forms.values.map { |form| "--as=#{form}" }

    private def place
      "-C #{Shellwords.escape(folder)}" unless folder == "."
    end
  end
end
