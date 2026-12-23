# frozen_string_literal: true

module Conveyance
  class Ruby
    class Settings < Data.define(:yaml)
      def to_options
        settings = ::Psych.safe_load(yaml, permitted_classes: [::RDoc::Options, Symbol])
        settings.is_a?(::RDoc::Options) ? settings : ::RDoc::Options.new(Hash(settings))
      rescue ::Psych::Exception, TypeError => error
        raise FileError.about(OPTIONS, "not settings that RDoc can read: #{error.message}. Fix that")
      end
    end
  end
end
