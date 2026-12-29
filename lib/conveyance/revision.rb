# frozen_string_literal: true

module Conveyance
  class Revision < Data.define(:file, :before, :after)
    def changed? = before != after

    def change_in(root) = Change.new(file: ReplacedFile.new(root:, file:), text: after, since: before)
  end
end
