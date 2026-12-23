# frozen_string_literal: true

module Conveyance
  class Change
    def initialize(file:, text:, since:)
      @file = file
      @text = text
      @since = since
    end

    def path = @file.file

    def expect = @file.expect(@since)

    def prepare
      # Kept before it's filled, so that a failure can't lose it.
      @draft = @file.draft
      @file.fill(@draft, @text)
    end

    def make = @file.replace(@draft, since: @since)

    def discard = @draft&.discard
  end
end
