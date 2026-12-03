# frozen_string_literal: true

namespace :bundle do
  desc "Fail when Gemfile.lock is out of step with the Gemfile or the gemspec"
  task :frozen do
    # A frozen bundle refuses to change Gemfile.lock, so the install fails
    # when the lockfile needs a change. --local keeps it off the network.
    sh({ "BUNDLE_FROZEN" => "true" }, "bundle", "install", "--local")
  end
end
