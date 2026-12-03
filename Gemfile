# frozen_string_literal: true

source "https://rubygems.org"

# Conveyance's gems, from conveyance.gemspec.
gemspec

# ferro-usage_lib is not on RubyGems.org, so Bundler builds it from its
# release tag, which compiles its Rust extension.
gem "ferro-usage_lib", git: "https://github.com/setdef/Ferro", tag: "ferro-usage_lib/v0.9.5",
  glob: "gems/usage_lib/*.gemspec"

# For contributors only. The Fledge build leaves these groups out of the
# app (Rakefile, build), so the app carries only what the gemspec lists.
group :development do
  gem "irb"
  gem "rake", "~> 13.0"
  gem "rdoc", "~> 8.0"
  gem "inch", "~> 0.4"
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
  gem "ostruct", "~> 0.6.3"
  gem "flog", "4.8.0"
  gem "steep"
end
