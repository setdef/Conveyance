# frozen_string_literal: true

module Conveyance
  class InstalledFolder < Data.define(:root, :path, :signs)
    # npm, pnpm, and Yarn install into the first. vcpkg installs what a manifest
    # asks for into the second, and Bundler installs into the third with its path
    # set so, as its deployment setting does.
    NAME = %r{(?:\A|/)(?:node_modules|vcpkg_installed|vendor/bundle)\z}

    # vcpkg finds its own folder, which has what it installs without a manifest,
    # by the first. The second is at the top of each app that Fledge builds, such
    # as Conveyance's, which has Ruby's headers in it.
    SIGNS = %w[.vcpkg-root fledge.cfg].freeze

    private_constant :NAME, :SIGNS

    def installed? = path.match?(NAME) || [*SIGNS, *signs].any? { |sign| File.exist?(File.join(root, path, sign)) }
  end
end
