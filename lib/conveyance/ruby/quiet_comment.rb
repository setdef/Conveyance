# frozen_string_literal: true

module Conveyance
  class Ruby
    class QuietComment < ::RDoc::Comment
      def self.warn(_message)
        # RDoc warned about the comment when it read the file.
      end
    end
  end
end
