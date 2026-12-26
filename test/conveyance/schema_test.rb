# frozen_string_literal: true

require_relative "../test_helper"
require "conveyance/ruby"

# conveyance.schema.kdl, against what Conveyance accepts.
class SchemaTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  SCHEMA = Ferro::Kdl::KdlDocument.parse(File.read(File.join(ROOT, "conveyance.schema.kdl"), encoding: Encoding::UTF_8)).nodes.first

  USAGE = Ferro::UsageLib::Spec.parse_file(File.join(ROOT, "conveyance.usage.kdl")).cmd.subcommands

  # The definitions in one that are a `name`.
  def inside(definition, name) = definition.children.nodes.select { |node| node.name.value == name }

  def label(definition) = definition.get(0).as_string

  # What each definition states, as Conveyance has it. A definition that states
  # anything else fails the test, since Conveyance would accept something else.
  def rule(node)
    assert_empty words_in(node) - %w[max prop children], label(node)
    assert_equal 1, node.children.get_arg("max").as_integer, label(node)
    nodes = inside(node, "children").flat_map do |children|
      assert_equal %w[node], words_in(children).uniq, label(node)
      inside(children, "node")
    end
    Conveyance::SettingsRule.new(name: label(node), parts: inside(node, "prop").map { |property| property_rule(property) } + nodes.map { |child| rule(child) })
  end

  def property_rule(property)
    assert_equal %w[required type enum], words_in(property), label(property)
    assert property.children.get_arg("required").as_bool, label(property)
    assert_equal "string", property.children.get_arg("type").as_string, label(property)
    values = property.children.get("enum").entries.map { |entry| entry.value.as_string }
    Conveyance::SettingsProperty.new(name: label(property), values:)
  end

  def words_in(definition) = definition.children.nodes.map { |node| node.name.value }

  def test_the_schema_has_the_words_and_values_that_conveyance_accepts
    assert_equal ["info", "node"], words_in(SCHEMA).uniq
    assert_equal Conveyance::Settings::RULE.parts, inside(SCHEMA, "node").map { |node| rule(node) }
  end

  def kinds = Conveyance::Settings::RULE.parts.first.parts

  def forms = kinds.first.parts.first.values

  def test_the_settings_have_the_name_of_the_kind_that_the_program_moves
    assert_equal [Conveyance::Ruby.label], kinds.map(&:name)
  end

  def test_the_example_of_a_kind_is_settings_that_list_it
    [Conveyance::Ruby].each { |kind| assert_equal [kind.label], Conveyance::Settings.parse(kind.example).kinds }
  end

  def test_the_command_line_takes_the_kinds_and_forms_that_the_settings_do
    USAGE.values_at("move", "check", "init").each do |command|
      assert_equal kinds.map(&:name), command.args.first.choices.choices
      assert_equal forms, command.flags.find { |flag| flag.name == "as" }.arg.choices.choices
    end
  end

  def test_comments_can_move_in_each_form
    assert_equal [Conveyance::Ruby::AsMarkdown, Conveyance::Ruby::AsWritten], forms.map { |form| Conveyance::Ruby.language(form, nil).manner.class }
  end
end
