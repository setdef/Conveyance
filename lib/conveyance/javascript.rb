# frozen_string_literal: true

require "json"

module Conveyance
  class JavaScript < Data.define(:reader)
    def self.label = "jsdoc"

    def self.layout = PackageLayout.new

    def self.example = "move { jsdoc }"

    def self.forms = []

    def self.language(_form, root, _folders = Folders.new) = new(reader: Reader.new(TypeScript.new(surroundings: Surroundings.of(root.path)), root: root.path))

    def layout = PackageLayout.new

    def read(sources) = survey(sources).reading

    def objections(_sources, _comments) = []

    def render(sources) = survey(sources).documentation.entries

    private def survey(sources) = Survey.new(reader.answers(sources))
  end
end

require_relative "javascript/pair_name"
require_relative "javascript/package_tree"
require_relative "javascript/package_layout"
require_relative "javascript/node_program"
require_relative "javascript/release"
require_relative "javascript/owners"
require_relative "javascript/ancestry"
require_relative "javascript/surroundings"
require_relative "javascript/installation"
require_relative "javascript/zipped_folder"
require_relative "javascript/zipped_installation"
require_relative "javascript/table_package"
require_relative "javascript/tabled_library"
require_relative "javascript/package_table"
require_relative "javascript/plug_and_play"
require_relative "javascript/type_script"
require_relative "javascript/launch"
require_relative "javascript/conversation"
require_relative "javascript/reader"
require_relative "javascript/name"
require_relative "javascript/words"
require_relative "javascript/span"
require_relative "javascript/check"
require_relative "javascript/possible_check"
require_relative "javascript/stake"
require_relative "javascript/traits"
require_relative "javascript/source_comment"
require_relative "javascript/site"
require_relative "javascript/declaration"
require_relative "javascript/subject"
require_relative "javascript/answer"
require_relative "javascript/objections"
require_relative "javascript/scope"
require_relative "javascript/finding"
require_relative "javascript/parameter_finding"
require_relative "javascript/address"
require_relative "javascript/overload"
require_relative "javascript/home"
require_relative "javascript/pair"
require_relative "javascript/survey"
require_relative "javascript/implementation_comments"
require_relative "javascript/documentation"
