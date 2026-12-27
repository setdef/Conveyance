# frozen_string_literal: true

require "ferro/usage_lib"
require_relative "page"

# The reference for the command line, from a Usage spec. A flag that several
# commands have is on the page once.
class CommandPage < ReferencePage
  # A flag, and the names of the commands that have it, or none for a flag of
  # the program. One of those that is +global+ can go after every command too.
  Flag = Data.define(:title, :usage, :valued, :text, :choices, :commands, :global)

  def initialize(spec_file)
    super()
    @spec = Ferro::UsageLib::Spec.parse_file(spec_file)
  end

  # The program's name.
  def bin = @spec.bin

  def about = @spec.about_long

  # What to type after the program's name.
  def usage = @spec.cmd.usage

  def examples = @spec.examples

  def exit_codes = @spec.exit_codes

  def commands = @spec.cmd.subcommands.values

  # Those of the commands, and then those of the program. Raises
  # KeyError for a flag that says one thing after one command and another after
  # another, since the page has room for one.
  def flags
    commands.flat_map { |command| command.flags.map { [it.usage, command] } }.group_by(&:first).map do |usage, pairs|
      having = pairs.map(&:last)
      alike = having.map { |command| command.flags.find { it.usage == usage } }.uniq { text(it) }
      raise KeyError, "#{usage} has #{alike.size} texts" unless alike.one?

      describe(alike.first, having.map(&:name))
    end + @spec.cmd.flags.map { describe(it, []) }
  end

  # What the help says about a command, an argument, or a flag.
  def text(part) = [part.help_long.to_s, "#{part.help}."].reject { ["", "."].include?(it) }.first

  # The values that a flag or an argument takes, or none when it takes any.
  def choices(argument) = argument&.choices&.choices.to_a

  # Every name of a flag, such as `-C, --project`.
  def title(flag) = [*flag.short.map { "-#{it}" }, *flag.long.map { "--#{it}" }].join(", ")

  # The part of an address that leads to a heading, as GitHub makes it.
  def anchor(heading) = heading.downcase.gsub(/[^\w\- ]/, "").tr(" ", "-")

  private def describe(flag, names) = Flag.new(title: title(flag), usage: flag.usage, valued: !flag.arg.nil?, text: text(flag), choices: choices(flag.arg), commands: names, global: flag.global)
end
