# frozen_string_literal: true

require "prism"
require "psych"
require "rbs"
require "rdoc"

module Conveyance
  class Ruby < Data.define(:manner, :folders)
    OPTIONS = ".rdoc_options"

    private_constant :OPTIONS

    def self.label = "rdoc"

    def self.layout = SourceFolders.new(Folders.new).layout

    def self.example = "move { rdoc as=markdown }"

    def self.forms = %w[markdown written]

    def self.language(form, _root, folders = Folders.new)
      raise Unready, "say how rdoc comments move: --as rdoc=markdown, for pages that RDoc builds, or --as rdoc=written, for pages that YARD builds" unless form

      new(manner: { "markdown" => AsMarkdown, "written" => AsWritten }.fetch(form).new, folders: SourceFolders.new(folders))
    end

    def layout = folders.layout

    def read(sources) = Survey.new(sources, manner, folders).reading

    def objections(sources, comments) = ProgramProof.new(sources, comments).problems

    def render(sources) = Files.new(sources, manner).entries
  end
end

require_relative "ruby/source_folder"
require_relative "ruby/root_folder"
require_relative "ruby/source_folders"
require_relative "ruby/lettered_item"
require_relative "ruby/lettered_list"
require_relative "ruby/label_token"
require_relative "ruby/bare_labels"
require_relative "ruby/markup_parser"
require_relative "ruby/hidden_note"
require_relative "ruby/rd_parser"
require_relative "ruby/line_ends"
require_relative "ruby/rd_table"
require_relative "ruby/block_source"
require_relative "ruby/block_mark"
require_relative "ruby/found_block"
require_relative "ruby/marked_text"
require_relative "ruby/code_fence"
require_relative "ruby/paragraph_line"
require_relative "ruby/paragraph"
require_relative "ruby/prose"
require_relative "ruby/code"
require_relative "ruby/spaced_text"
require_relative "ruby/inline_markdown"
require_relative "ruby/table"
require_relative "ruby/container"
require_relative "ruby/block_parser"
require_relative "ruby/markdown_comment"
require_relative "ruby/marked_comment"
require_relative "ruby/term"
require_relative "ruby/list_markdown"
require_relative "ruby/markdown"
require_relative "ruby/directives"
require_relative "ruby/hidden_lines"
require_relative "ruby/notices"
require_relative "ruby/tool_section"
require_relative "ruby/readable_text"
require_relative "ruby/quiet_comment"
require_relative "ruby/code_directives"
require_relative "ruby/comment_parts"
require_relative "ruby/staying_lines"
require_relative "ruby/snippet"
require_relative "ruby/snippets"
require_relative "ruby/text_above"
require_relative "ruby/objection"
require_relative "ruby/hidden_sections"
require_relative "ruby/rdoc_directive"
require_relative "ruby/directive_search"
require_relative "ruby/rdoc_directives"
require_relative "ruby/rdoc_markings"
require_relative "ruby/as_written"
require_relative "ruby/as_markdown"
require_relative "ruby/inline_types"
require_relative "ruby/torn_types"
require_relative "ruby/objections"
require_relative "ruby/comment_block"
require_relative "ruby/comment_blocks"
require_relative "ruby/loaded_text"
require_relative "ruby/unopened_files"
require_relative "ruby/ruby_parser"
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
require_relative "ruby/subject"
require_relative "ruby/member"
require_relative "ruby/constant"
require_relative "ruby/method"
require_relative "ruby/namespace"
require_relative "ruby/documentation"
require_relative "ruby/doc_comment"
require_relative "ruby/settings"
require_relative "ruby/document_list"
require_relative "ruby/exclusion"
require_relative "ruby/folder_tree"
require_relative "ruby/file_choice"
require_relative "ruby/documented_files"
require_relative "ruby/texts"
require_relative "ruby/files"
require_relative "ruby/homes"
require_relative "ruby/survey"
