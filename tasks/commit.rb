# frozen_string_literal: true

require "open3"

# The files of a project as a commit of its repository has them.
class Commit
  def initialize(root, revision)
    @root = root
    @revision = revision
  end

  # The text of +path+, or nil when the commit has no such file.
  def read(path)
    text, success = git("show", "#{@revision}:#{path}")
    text.force_encoding(Encoding::UTF_8) if success
  end

  # The files that differ from +other+, or nil when git can't tell, as when
  # the repository lacks its commit. A rename counts as both of its files.
  def changed_since(other)
    names, success = git("diff", "--name-only", "--no-renames", "-z", other.revision, @revision)
    names.force_encoding(Encoding::UTF_8).split("\0") if success
  end

  # Whether the repository has the tag +name+.
  def tag?(name) = git("rev-parse", "--quiet", "--verify", "refs/tags/#{name}").last

  protected attr_reader :revision

  private def git(*words)
    out, _err, status = Open3.capture3("git", *words, chdir: @root, binmode: true)
    [out, status.success?]
  end
end
