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

  # Fails a test that a Node.js without an answer would keep waiting, whichever
  # reader asks. Verification can't tell whether a test that never ends detects a
  # defect.
  module Deadline
    def ask(question) = Timeout.timeout(30) { super }
  end

  Conveyance::JavaScript::Conversation.prepend(Deadline)

  # A reader of a project without settings for TypeScript.
  class Reader < Conveyance::JavaScript::Reader
    # The project's root.
    ROOT = File.dirname(SIX.path)

    def initialize(typescript, root: ROOT, **) = super
  end

  # One Node.js for each version answers every test, since starting it takes longer
  # than a test.
  LANGUAGES = [SIX, SEVEN].to_h { |typescript| [typescript, Conveyance::JavaScript.new(reader: Reader.new(typescript))] }.freeze
end
