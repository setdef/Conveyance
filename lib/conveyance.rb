# frozen_string_literal: true

require_relative "conveyance/version"
require_relative "conveyance/path"
require_relative "conveyance/place"
require_relative "conveyance/edit"
require_relative "conveyance/source_text"
require_relative "conveyance/sources"
require_relative "conveyance/comment"
require_relative "conveyance/entry"
require_relative "conveyance/problem"
require_relative "conveyance/reading"
require_relative "conveyance/move"
require_relative "conveyance/placement"
require_relative "conveyance/declarations"
require_relative "conveyance/destination"
require_relative "conveyance/pairing"
require_relative "conveyance/proof"
require_relative "conveyance/rewrite"
require_relative "conveyance/plan"
require_relative "conveyance/draft"
require_relative "conveyance/project_file"
require_relative "conveyance/project"

module Conveyance
  class Error < StandardError
  end
end
