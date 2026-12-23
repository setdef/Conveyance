# frozen_string_literal: true

require "prism"
require "psych"
require "rbs"
require "rdoc"

module Conveyance
  class Ruby
    OPTIONS = ".rdoc_options"

    LAYOUT = Layout.new(folders: %w[lib sig], patterns: ["lib/**/*.rb", "sig/**/*.rbs", OPTIONS])

    private_constant :OPTIONS

    def read(sources)
      files = Files.new(sources)
      declarations = files.declarations
      found = files.comments
      comments = found.map(&:to_comment)
      objections = found.flat_map(&:problems)
      Reading.new(comments:, declarations:, problems: objections.empty? ? ProgramProof.new(sources, comments).problems : objections)
    end

    def render(sources) = Files.new(sources).documentation.entries
  end
end

require_relative "ruby/paragraph"
require_relative "ruby/prose"
require_relative "ruby/code"
require_relative "ruby/spaced_document"
require_relative "ruby/markdown"
require_relative "ruby/directives"
require_relative "ruby/readable_text"
require_relative "ruby/comment_parts"
require_relative "ruby/staying_lines"
require_relative "ruby/snippet"
require_relative "ruby/snippets"
require_relative "ruby/text_above"
require_relative "ruby/objection"
require_relative "ruby/comment_block"
require_relative "ruby/comment_blocks"
require_relative "ruby/rdoc_source"
require_relative "ruby/ruby_text"
require_relative "ruby/program"
require_relative "ruby/program_proof"
require_relative "ruby/scope"
require_relative "ruby/rbs_comment"
require_relative "ruby/declaration"
require_relative "ruby/signature_node"
require_relative "ruby/signature"
require_relative "ruby/rbs_text"
require_relative "ruby/seen_text"
require_relative "ruby/subject"
require_relative "ruby/member"
require_relative "ruby/constant"
require_relative "ruby/method"
require_relative "ruby/namespace"
require_relative "ruby/documentation"
require_relative "ruby/doc_comment"
require_relative "ruby/settings"
require_relative "ruby/files"
