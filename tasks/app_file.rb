# frozen_string_literal: true

require_relative "archive"
require_relative "gem_file"
require_relative "npm_package"

# A file that a person gets an app from: an archive, a gem, or a package for
# npm, as `fledge build` writes them. tasks/check_app.rb installs one and uses
# the app, and asks each the same:
#
# install(folder)::     Puts the app in +folder+, the way a person installs it.
# app(folder)::         The app's folder there, which has its notices.
# ruby(folder)::        The Ruby that the installed app runs on.
# command(folder)::     The words that start the app.
# environment(folder):: What the app gets of an environment.
# ctrl_c(folder)::      What presses Ctrl-C while the app prints.
# interrupted::         How Ctrl-C ends the app.
# words::               The words that reach the app as they are.
module AppFile
  def self.at(path)
    kind = { ".gem" => GemFile, ".tgz" => NpmPackage }.fetch(File.extname(path), Archive)
    kind.at(path)
  end
end
