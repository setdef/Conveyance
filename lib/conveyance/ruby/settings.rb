# frozen_string_literal: true

module Conveyance
  class Ruby
    class Settings < Data.define(:yaml)
      def to_options
        # RDoc makes a pattern of the list in `exclude` only when asked for it.
        given.tap(&:exclude)
      rescue ::Psych::Exception, TypeError, NoMethodError, RegexpError => error
        raise FileError.about(OPTIONS, "not settings that RDoc can read: #{error.message}. Fix that")
      end

      private def given
        settings = ::Psych.safe_load(yaml, permitted_classes: [::RDoc::Options, Symbol])
        settings.is_a?(::RDoc::Options) ? settings : ::RDoc::Options.new(Hash(settings))
      end
    end
  end
end
