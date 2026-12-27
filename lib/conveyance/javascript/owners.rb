# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Owners < Data.define(:ids)
      def self.trusted_with(project) = new(ids: [0, Process.euid, File.stat(project).uid])

      def own?(path)
        # Anyone can make a node_modules folder in a folder that everyone can write to,
        # such as /tmp. Nobody but the administrator can give a file to another user.
        ids.include?(File.lstat(path).uid)
      end
    end
  end
end
