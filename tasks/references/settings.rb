# frozen_string_literal: true

require "ferro/kdl"
require_relative "page"

# The reference for the settings file, from its KDL Schema.
class SettingsPage < ReferencePage
  # A node or a property that the file can have. +path+ has the names of the nodes
  # around it, and then its own.
  class Word < Data.define(:definition, :path)
    def name = path.last

    # What it is for.
    def text = definition.get("description").as_string

    def property? = definition.name.value == "prop"

    # The values that it can have, or none when it can have any.
    def choices = definition.children.get("enum")&.entries.to_a.map { it.value.as_string }

    # Whether files and folders come after it.
    def paths? = !definition.children.get("value").nil?

    def required? = property? && definition.children.get_arg("required").as_bool

    # The words in it.
    def words = SettingsPage.words_in(definition.children, path) + within

    private def within
      children = definition.children.get("children")
      children ? SettingsPage.words_in(children.children, path) : []
    end
  end

  # The words that +document+ defines, in the words of +path+.
  def self.words_in(document, path)
    document.nodes.select { %w[node prop].include?(it.name.value) }.map { Word.new(definition: it, path: [*path, it.get(0).as_string]) }
  end

  def initialize(schema_file)
    super()
    @schema = Ferro::Kdl::KdlDocument.parse(File.read(schema_file, encoding: Encoding::UTF_8)).nodes.first
  end

  # Every word, each above those in it.
  def words = SettingsPage.words_in(@schema.children, []).flat_map { below(it) }

  # What a person writes after a word that has others in it: its properties, and
  # braces. Those can be left out where there is a property.
  def inside(word)
    properties, nodes = word.words.partition(&:property?)
    named = properties.map { "`#{it.name}`" }
    braces = named.empty? ? "Braces" : "braces if you need them" if nodes.any?
    [*named, *braces].join(", and then ")
  end

  private def below(word) = [word, *word.words.flat_map { below(it) }]
end
