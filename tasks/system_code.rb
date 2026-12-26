# frozen_string_literal: true

require "prism"

# What in a file of Ruby can have another result on macOS or Windows than on
# Linux, so that a change to the file has to be tested there. It goes by the
# constructs that the file's code has, so it needs no list of files, and a
# file counts from the commit that first makes it depend on the system.
class SystemCode
  # A group of constructs, and why each can differ: +constants+ are names that
  # the code reads, +calls+ are methods that it calls on anything, and +on+
  # holds those that count only when called on a constant.
  Group = Struct.new(:reason, :constants, :calls, :on)

  GROUPS = [
    Group.new("signals and processes are each system's own", %w[Signal SignalException Interrupt Process Open3 PTY],
      %w[trap spawn system exec fork popen `], {}),
    Group.new("it calls the system's own libraries", %w[Fiddle], [], {}),
    Group.new("one failure has another error on each system", %w[Errno], [], {}),
    Group.new("it asks which system it is on", %w[RUBY_PLATFORM RbConfig Etc File::ALT_SEPARATOR File::PATH_SEPARATOR File::NULL],
      %w[win_platform?], {}),
    Group.new("links, permissions, and which names are one file differ",
      [], %w[symlink symlink? readlink realpath realdirpath lstat stat identical? chmod chown lchmod umask writable? readable? executable?], {}),
    Group.new("writing and replacing a file differ", %w[Tempfile], %w[rename fsync fdatasync flock truncate], {}),
    Group.new("a folder lists its files in the system's order", %w[Find],
      %w[glob children each_child entries each_entry foreach], { "Dir" => %w[[] each] }),
    # macOS and Windows take two spellings of a name for one file (#46).
    Group.new("the case of a name counts on some systems alone", %w[File::FNM_CASEFOLD File::FNM_SYSCASE File::FNM_PATHNAME File::FNM_DOTMATCH],
      %w[fnmatch fnmatch? casecmp casecmp?], {}),
    Group.new("a path is written and resolved in each system's way", [],
      %w[expand_path absolute_path absolute_path? relative_path_from cleanpath], { "Dir" => %w[pwd chdir home tmpdir mktmpdir] }),
    Group.new("the locale and the default encodings are the system's", %w[Encoding ENV],
      %w[encoding force_encoding set_encoding locale_charmap], {}),
  ].freeze

  # Each construct of +source+ that can differ, with why, or nil when +source+
  # isn't Ruby that Prism can read, so that nothing can be told of it.
  def self.uses(source)
    result = Prism.parse(source)
    return unless result.success?

    new.tap { |finder| result.value.accept(finder.visitor) }.found
  end

  attr_reader :found

  def initialize
    @found = []
  end

  def visitor = Walk.new(self)

  def constant(name)
    bare = name.delete_prefix("::")
    GROUPS.each { |group| add(bare, group) if group.constants.include?(bare) }
  end

  def call(name, receiver)
    GROUPS.each { |group| add(receiver ? "#{receiver}.#{name}" : name, group) if group.calls.include?(name) || group.on[receiver]&.include?(name) }
  end

  private def add(construct, group)
    use = "#{construct} (#{group.reason})"
    @found << use unless @found.include?(use)
  end

  # Visits each node of a file's syntax tree. Comments and strings are no code.
  class Walk < Prism::Visitor
    def initialize(found)
      super()
      @found = found
    end

    def visit_call_node(node)
      @found.call(node.name.to_s, name_of(node.receiver))
      super
    end

    # In paths.map(&:realpath), the symbol names a method that is called.
    def visit_block_argument_node(node)
      method = node.expression
      @found.call(method.unescaped, nil) if method.is_a?(Prism::SymbolNode)
      super
    end

    def visit_constant_read_node(node)
      @found.constant(node.name.to_s)
      super
    end

    def visit_constant_path_node(node)
      name = name_of(node)
      @found.constant(name) if name
      super
    end

    def visit_x_string_node(node)
      @found.call("`", nil)
      super
    end

    def visit_interpolated_x_string_node(node)
      @found.call("`", nil)
      super
    end

    # The name of the constant that +node+ reads, or nil when it reads none or
    # only the running code knows of what, as in self.class::LIMIT.
    private def name_of(node)
      node.full_name if node.is_a?(Prism::ConstantReadNode) || node.is_a?(Prism::ConstantPathNode)
    rescue Prism::ConstantPathNode::DynamicPartsInConstantPathError
      nil
    end
  end
end
