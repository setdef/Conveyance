# frozen_string_literal: true

module Conveyance
  class Location < Data.define(:root, :file)
    def exist?
      explaining do
        # Sees a link that leads nowhere, too.
        File.lstat(full)
        true
      rescue Errno::ENOENT, Errno::ENOTDIR
        false
      end
    end

    private def full = File.join(root, file)

    private def explaining
      yield
    rescue SystemCallError => error
      raise FileError.about(file, "#{SystemCallError.new(nil, error.errno).message}. Fix that")
    end

    # Where the path leads, which has to be in the project.
    private def confined(kind)
      target = explaining { File.realpath(full) }
      raise FileError.about(file, "a link to #{kind} outside the project. Remove the link") unless "#{target}/".start_with?("#{File.realpath(root)}/")

      target
    end
  end
end
