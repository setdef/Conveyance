# frozen_string_literal: true

require "shellwords"

module Conveyance
  class CommandText < Data.define(:kinds, :form, :folder)
    def to_s = "conveyance move #{kinds.join(' ')} --as=#{form}#{place}"

    private def place
      " -C #{Shellwords.escape(folder)}" unless folder == "."
    end
  end
end
