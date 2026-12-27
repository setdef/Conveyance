# frozen_string_literal: true

module Conveyance
  class FileIdentity < Data.define(:device, :inode)
    def self.of(path)
      stat = File.stat(path)
      new(device: stat.dev, inode: stat.ino)
    end

    def self.there(path) = (of(path) if File.exist?(path))
  end
end
