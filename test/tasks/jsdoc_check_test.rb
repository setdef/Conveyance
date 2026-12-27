# frozen_string_literal: true

require_relative "../test_helper"
require "conveyance/javascript"
require_relative "../../tasks/typescript_packages"
require_relative "../../tasks/app_check"
require_relative "../../tasks/jsdoc_check"

class JsdocCheckTest < Minitest::Test
  NODE = File.dirname(Conveyance::JavaScript::NodeProgram.installed.path)

  # Runs exe/conveyance on this Ruby, or a program that does nothing, as an app.
  def check(folder, script, typescript)
    app = File.join(folder, "conveyance#{'.cmd' if Gem.win_platform?}")
    command = [RbConfig.ruby, "-I", File.expand_path("../../lib", __dir__), script].map { |word| %("#{word}") }.join(" ")
    File.write(app, Gem.win_platform? ? "@#{command} %*\r\n" : "#!/bin/sh\nexec #{command} \"$@\"\n")
    File.chmod(0o755, app)
    JsdocCheck.new(app: AppCheck::Run.new([app], environment: { "PATH" => NODE }), typescript:).call
  end

  def test_passes_an_app_that_moves_the_comments
    TypeScriptPackages.pinned.each do |typescript|
      Dir.mktmpdir { |folder| assert check(folder, File.expand_path("../../exe/conveyance", __dir__), typescript) }
    end
  end
end
