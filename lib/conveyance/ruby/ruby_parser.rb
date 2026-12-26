# frozen_string_literal: true

module Conveyance
  class Ruby
    class RubyParser < ::RDoc::Parser::Ruby
      def initialize(...)
        super
        @preprocess.extend(UnopenedFiles)
      end
    end
  end
end
