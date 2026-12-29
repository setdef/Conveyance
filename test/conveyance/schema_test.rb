# frozen_string_literal: true

require_relative "../test_helper"
require "conveyance/ruby/tools"
require "conveyance/javascript"
require "conveyance/doxygen"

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
    assert_empty words_in(node) - %w[max prop children value], label(node)
    assert_equal 1, node.children.get_arg("max").as_integer, label(node)
    return arguments_rule(node) if words_in(node).include?("value")

    nodes = inside(node, "children").flat_map do |children|
      assert_equal %w[node], words_in(children).uniq, label(node)
      inside(children, "node")
    end
    parts = inside(node, "prop").map { |property| property_rule(property) } + nodes.map { |child| rule(child) }
    Conveyance::SettingsRule.new(name: label(node), parts:)
  end

  # A node with values takes folders, or for `leave` files and folders, at least one.
  def arguments_rule(node)
    assert_equal %w[max value], words_in(node), label(node)
    value = inside(node, "value").first
    assert_equal %w[min type], words_in(value), label(node)
    assert_equal 1, value.children.get_arg("min").as_integer, label(node)
    assert_equal "string", value.children.get_arg("type").as_string, label(node)
    ((label(node) == "leave") ? Conveyance::SettingsPathsRule : Conveyance::SettingsFoldersRule).new(name: label(node))
  end

  def property_rule(property)
    assert_equal %w[required type enum], words_in(property), label(property)
    assert property.children.get_arg("required").as_bool, label(property)
    assert_equal "string", property.children.get_arg("type").as_string, label(property)
    values = property.children.get("enum").entries.map { |entry| entry.value.as_string }
    Conveyance::SettingsPropertyRule.new(name: label(property), values:)
  end

  def words_in(definition) = definition.children.nodes.map { |node| node.name.value }

  # The rule without its remedies, which the schema doesn't have.
  def stated(rule)
    rule.is_a?(Conveyance::SettingsPropertyRule) ? rule : rule.with(remedy: nil, parts: rule.parts.map { |part| stated(part) })
  end

  def test_the_schema_has_the_words_and_values_that_conveyance_accepts
    assert_equal ["info", "node"], words_in(SCHEMA).uniq
    assert_equal Conveyance::Settings::RULE.parts.map { |part| stated(part) }, inside(SCHEMA, "node").map { |node| rule(node) }
  end

  def kinds = Conveyance::Settings::RULE.parts.first.parts

  def forms = kinds.first.parts.first.values

  PROGRAM = [Conveyance::Ruby::Kind.new, Conveyance::JavaScript::Kind.new, Conveyance::Doxygen::Kind.new].freeze

  def test_the_settings_have_the_names_of_the_kinds_that_the_program_moves
    assert_equal PROGRAM.map(&:label), kinds.map(&:name)
  end

  def test_the_example_of_a_kind_is_settings_that_list_it
    PROGRAM.each { |kind| assert_equal [kind.label], Conveyance::Settings.parse(Conveyance::MoveBlock.example(kind).to_s).kinds }
  end

  def test_the_remedy_for_a_kind_is_settings_that_list_it_in_each_form
    listed = kinds.map { |kind| kind.remedy.split(" or ").map { |text| Conveyance::Settings.parse(text).listed.transform_values(&:form) } }

    assert_equal PROGRAM.map { |kind| (kind.forms.empty? ? [nil] : kind.forms).map { |form| { kind.label => form } } }, listed
  end

  def test_the_command_line_takes_the_kinds_and_forms_that_the_settings_do
    USAGE.values_at("move", "check", "init").each do |command|
      assert_equal kinds.map(&:name), command.args.first.choices.choices
      assert_equal forms + forms.map { |form| "rdoc=#{form}" }, command.flags.find { |flag| flag.name == "as" }.arg.choices.choices
    end
  end

  def test_each_kind_has_the_forms_that_its_settings_do
    assert_equal kinds.map { |kind| kind.parts.grep(Conveyance::SettingsPropertyRule).flat_map(&:values) }, PROGRAM.map(&:forms)
  end

  def test_comments_can_move_in_each_form
    assert_equal "say how rdoc comments move: --as rdoc=markdown, for pages that RDoc builds, or --as rdoc=written, for pages that YARD builds", assert_raises(Conveyance::Unready) { Conveyance::Ruby::Kind.new.language(nil, nil) }.message
    assert_equal [Conveyance::Ruby::AsMarkdown, Conveyance::Ruby::AsWritten], forms.map { |form| Conveyance::Ruby::Kind.new.language(form, nil).manner.class }
  end
end
