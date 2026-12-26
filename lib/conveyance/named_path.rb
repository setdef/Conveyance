# frozen_string_literal: true

module Conveyance
  class NamedPath < Data.define(:given, :from)
    def identity
      FileIdentity.of(GivenPath.new(given:, from:).followed)
    rescue SystemCallError => error
      raise Unready, "--only can't find #{given}: #{SystemCallError.new(nil, error.errno).message}"
    end
  end
end
