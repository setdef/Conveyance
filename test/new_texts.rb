# frozen_string_literal: true

require_relative "test_helper"

module NewTexts
  # What each file that a run with `plan` alone changes is to say, by its path.
  def new_texts(plan) = Conveyance::WholePlan.new(plans: [plan], unread: [], left_out: []).changes.to_h { |revision| [revision.file, revision.after] }
end
