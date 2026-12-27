# frozen_string_literal: true

require "etc"
require_relative "mutation_run"
require_relative "mutation_scope"

desc "Rate the code with RubyCritic, and fail on a score below the floor"
task(:rubycritic) { sh "bundle exec rubycritic --no-browser --minimum-score 95.8 exe lib sig" }

# Without --jobs, Steep uses only two processes where CI is set, also on a
# contributor's computer.
desc "Type-check lib/ against sig/ with Steep"
task(:steep) { sh "bundle exec steep check --jobs #{Etc.nprocessors.clamp(1, 8)}" }

desc "Fail when a doc comment in lib/ would move onto its declaration in sig/"
task(:conveyance) { sh "bundle exec ruby exe/conveyance check" }

desc "Check every file's copyright and license against the REUSE Specification"
task(:reuse) { sh "reuse lint" }

desc "Check Cutter's settings and the changelog by the rules its workflows apply"
task(:cutter) { sh "cutter lint" }

desc "Fail on a switched-off check that has no alibi in .config/alibi/"
task(:alibi) { sh "alibi" }

desc "Check the rules that span files, listed in .config/crosslint/config.kdl"
task(:crosslint) { sh "crosslint check" }

# The gate leaves this task out. A weekly run on GitHub
# (.github/workflows/mutation.yml) sets CI, and then pym verifies every file of
# lib/. Elsewhere it verifies only the files that tasks/mutation_scope.rb
# selects, which can leave a defect for the weekly run to find, since pym's
# incremental mode doesn't reuse a result once a file in scope changes.
# pym runs beside the bundle, not inside it: it sets up the project's bundle
# for the processes that run the tests. Under bundle exec Ruby can't load a
# gem the bundle doesn't list, so the task runs gem and pym with Bundler's
# environment cleared. Clearing it drops BUNDLE_PATH too, and without that pym
# finds none of the installed gems, so the task passes it back. Another project
# can install a newer pym into the same Ruby, so the task names the version.
desc "Run mutation testing with pym; .config/pym/config.kdl holds the options"
task :mutation do
  files = MutationScope.new(Dir.pwd, err: $stderr).files if ENV.fetch("CI", "").empty?
  next if files == []

  download = IO.popen(%w[mise where github:setdef/PokaYokeMutation], &:read).chomp
  version = File.basename(download)
  bundle_path = ENV.fetch("BUNDLE_PATH", nil)
  Bundler.with_unbundled_env do
    unless system("gem", "list", "--silent", "--installed", "pym", "--version", version)
      sh "gem", "install", "--local", "--no-document", File.join(download, "pym.gem")
    end
    scope = files.to_a.flat_map { ["--scope", it] }
    abort unless MutationRun.new(Dir.pwd).pass?({ "BUNDLE_PATH" => bundle_path }, "pym", "_#{version}_", "verify", *scope)
  end
end
