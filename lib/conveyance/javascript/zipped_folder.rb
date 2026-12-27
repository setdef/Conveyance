# frozen_string_literal: true

require "zip"

module Conveyance
  class JavaScript
    class ZippedFolder < Data.define(:archive, :name)
      PATH = %r{\A(.+\.zip)/(.+)\z}

      private_constant :PATH

      def self.at(path)
        archive, name = path.match(PATH)&.captures
        new(archive:, name:) if archive && name && File.file?(archive)
      end

      def path = File.join(archive, name)

      def read(file) = Zip::File.open(archive) { |zip| zip.read("#{name}/#{file}") }.force_encoding(Encoding::UTF_8)
    end
  end
end
