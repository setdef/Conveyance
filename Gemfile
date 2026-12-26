# frozen_string_literal: true

source "https://rubygems.org"

# Conveyance's gems, from conveyance.gemspec.
gemspec

# ferro-usage_lib and ferro-kdl, which the gemspec lists, are on no gem server.
# Bundler takes each from its release tag, and compiles its Rust extension.
gem "ferro-usage_lib", git: "https://github.com/setdef/Ferro", tag: "ferro-usage_lib/v0.12.0", glob: "gems/usage_lib/*.gemspec"
gem "ferro-kdl", git: "https://github.com/setdef/Ferro", tag: "ferro-kdl/v0.6.0", glob: "gems/kdl/*.gemspec"

# For contributors only. The app that Fledge builds has the gems of none of
# these groups.
group :development do
  gem "irb"
  gem "rake", "~> 13.0"
end

group :test do
  gem "minitest", "~> 6.0"
  gem "minitest-mock"
  # Measures test coverage, and fails below 100% of lines and branches.
  gem "simplecov", "~> 1.3"
end

# The checks that read the code and don't run it.
group :check do
  gem "rubocop", "~> 1.21"
  gem "rubycritic", "~> 5.0"
  gem "steep"
end
