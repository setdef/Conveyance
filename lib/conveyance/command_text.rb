# frozen_string_literal: true

require "shellwords"

module Conveyance
  class CommandText < Data.define(:kinds, :forms, :folder, :paths)
    def init = ["conveyance", "init", *kinds, *manner, place].compact.join(" ")

    def manner = forms.map { |kind, form| kinds.one? ? "--as=#{form}" : "--as #{kind}=#{form}" }

    private def place
      "-C #{Shellwords.escape(folder)}" unless folder == "."
    end
  end
end
