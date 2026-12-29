# frozen_string_literal: true

module Conveyance
  class ProjectText < Data.define(:sources, :unread)
    def told_by(given) = with(unread: unread.map { |file| file.told_by(given) })
  end
end
