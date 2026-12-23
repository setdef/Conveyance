# frozen_string_literal: true

require_relative "mutation_scope"

desc "Rate the code with RubyCritic, and fail on a score below the floor"
task(:rubycritic) { sh "bundle exec rubycritic --no-browser --minimum-score 95.8 exe lib sig" }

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

# CI verifies every file of lib/. Elsewhere pym verifies the files where the
# change can make the tests miss a defect (tasks/mutation_scope.rb), since its
# incremental mode doesn't reuse a result once a file in scope changes.
# pym runs beside the bundle, not inside it: it sets up the project's bundle
# for the processes that run the tests. Under bundle exec Ruby can't load a
# gem the bundle doesn't list, so the task runs gem and pym with Bundler's
# environment cleared. Clearing it drops BUNDLE_PATH too, and without that pym
# finds none of the installed gems, so the task passes it back. Another project
# can install a newer pym into the same Ruby, so the task names the version.
desc "Run mutation testing with pym; .config/pym/config.kdl holds the options"
task :mutation do
  files = MutationScope.new(Dir.pwd).files if ENV.fetch("CI", "").empty?
  next puts("rake mutation: skipped. Since origin/trunk, you haven't changed lib/ or removed a line of a test.") if files == []

  download = IO.popen(%w[mise where github:setdef/PokaYokeMutation], &:read).chomp
  version = File.basename(download)
  bundle_path = ENV.fetch("BUNDLE_PATH", nil)
  Bundler.with_unbundled_env do
    unless system("gem", "list", "--silent", "--installed", "pym", "--version", version)
      sh "gem", "install", "--local", "--no-document", File.join(download, "pym.gem")
    end
    scope = files.to_a.flat_map { ["--scope", it] }
    sh({ "BUNDLE_PATH" => bundle_path }, "pym", "_#{version}_", "verify", *scope)
  end
end
