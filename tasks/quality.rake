# frozen_string_literal: true

desc "Rate the code with RubyCritic"
task(:rubycritic) { sh "bundle exec rubycritic --no-browser exe lib sig" }

desc "Type-check lib/ against sig/ with Steep"
task(:steep) { sh "bundle exec steep check" }

desc "Check every file's copyright and license against the REUSE Specification"
task(:reuse) { sh "reuse lint" }

desc "Fail on a switched-off check that has no alibi in .config/alibi/"
task(:alibi) { sh "alibi" }

desc "Check the rules that span files, listed in .config/crosslint/config.kdl"
task(:crosslint) { sh "crosslint check" }

# pym runs beside the bundle, not inside it: it sets up the project's bundle
# for the processes that run the tests. Under bundle exec Ruby can't load a
# gem the bundle doesn't list, so the task starts pym with Bundler's
# environment cleared. Clearing it drops BUNDLE_PATH too, and without that pym
# finds none of the installed gems, so the task passes it back.
desc "Run mutation testing with pym; .config/pym/config.kdl holds the options"
task :mutation do
  bundle_path = ENV.fetch("BUNDLE_PATH", nil)
  Bundler.with_unbundled_env do
    sh({ "BUNDLE_PATH" => bundle_path }, "pym verify")
  end
end
