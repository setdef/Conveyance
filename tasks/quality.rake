# frozen_string_literal: true

# The floor is the score the code has. Raise it when the score rises.
desc "Rate the code with RubyCritic, and fail on a score below the floor"
task(:rubycritic) { sh "bundle exec rubycritic --no-browser --minimum-score 95.42 exe lib sig" }

desc "Type-check lib/ against sig/ with Steep"
task(:steep) { sh "bundle exec steep check" }

desc "Check every file's copyright and license against the REUSE Specification"
task(:reuse) { sh "reuse lint" }

desc "Check Cutter's settings and the changelog by the rules its workflows apply"
task(:cutter) { sh "cutter lint" }

desc "Fail on a switched-off check that has no alibi in .config/alibi/"
task(:alibi) { sh "alibi" }

desc "Check the rules that span files, listed in .config/crosslint/config.kdl"
task(:crosslint) { sh "crosslint check" }

# pym runs beside the bundle, not inside it: it sets up the project's bundle
# for the processes that run the tests. Under bundle exec Ruby can't load a
# gem the bundle doesn't list, so the task runs gem and pym with Bundler's
# environment cleared. Clearing it drops BUNDLE_PATH too, and without that pym
# finds none of the installed gems, so the task passes it back. Another project
# can install a newer pym into the same Ruby, so the task names the version.
desc "Run mutation testing with pym; .config/pym/config.kdl holds the options"
task :mutation do
  download = IO.popen(%w[mise where github:setdef/PokaYokeMutation], &:read).chomp
  version = File.basename(download)
  bundle_path = ENV.fetch("BUNDLE_PATH", nil)
  Bundler.with_unbundled_env do
    unless system("gem", "list", "--silent", "--installed", "pym", "--version", version)
      sh "gem", "install", "--local", "--no-document", File.join(download, "pym.gem")
    end
    sh({ "BUNDLE_PATH" => bundle_path }, "pym", "_#{version}_", "verify")
  end
end
