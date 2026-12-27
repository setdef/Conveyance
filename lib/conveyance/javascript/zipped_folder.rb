# frozen_string_literal: true

require "zip"

module Conveyance
  class JavaScript
    class ZippedFolder < Data.define(:archive, :name)
      # Anchored, so that a path with a line end in it isn't taken for a part of it.
      PATH = %r{\A(.+\.zip)/(.+)\z}

      private_constant :PATH

      def self.at(path)
        archive, name = path.match(PATH)&.captures
        new(archive:, name: name.to_s) if archive && File.file?(archive)
      end

      def path = File.join(archive, name)

      def read(file) = Zip::File.open(archive) { |zip| zip.read("#{name}/#{file}") }.force_encoding(Encoding::UTF_8)
    end
  end
end
