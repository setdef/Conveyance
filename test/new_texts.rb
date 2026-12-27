# frozen_string_literal: true

require_relative "test_helper"

module NewTexts
  # What each file that `plan` changes is to say, by its path.
  def new_texts(plan) = plan.changes.to_h { |revision| [revision.file, revision.after] }
end
