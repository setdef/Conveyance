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

    def make = @file.replace(@text, since: @since)
  end
end
