# frozen_string_literal: true

require_relative "test_helper"
require "conveyance/javascript"
require "timeout"
require_relative "../tasks/typescript_packages"

# The versions of TypeScript that mise.toml lists, for tests that read JavaScript.
module PinnedTypeScript
  # One of them, as a project has it installed.
  Installed = Data.define(:path) do
    def facts = { folder: path, library: nil, programs: {} }
  end

  SIX, SEVEN = TypeScriptPackages.pinned.map { |packages| Installed.new(path: packages.folder) }

  # A reader that a Node.js without an answer can't keep waiting.
  class Reader < Conveyance::JavaScript::Reader
    # A project without settings for TypeScript.
    ROOT = File.dirname(SIX.path)

    def initialize(typescript, root: ROOT, **) = super

    def answers(sources) = Timeout.timeout(30) { super }
  end

  # One Node.js for each version answers every test, since starting it takes longer
  # than a test.
  LANGUAGES = [SIX, SEVEN].to_h { |typescript| [typescript, Conveyance::JavaScript.new(reader: Reader.new(typescript))] }.freeze
end
