# frozen_string_literal: true

module Conveyance
  class Ruby < Data.define(:form, :folders)
    OPTIONS = ".rdoc_options"

    private_constant :OPTIONS

    def layout = folders.layout

    def read(sources) = loaded { Survey.new(sources, manner, folders).reading }

    def objections(sources, comments) = loaded { ProgramProof.new(sources, comments).problems }

    def render(sources) = loaded { Files.new(sources, manner).entries }

    def manner = loaded { { "markdown" => AsMarkdown, "written" => AsWritten }.fetch(form).new }

    # RDoc, RBS, and Prism take longer to load than everything else, so they wait
    # until a run has said that it reads the project.
    private def loaded
      require_relative "ruby/tools"
      yield
    end
  end
end

require_relative "ruby/source_folder"
require_relative "ruby/root_folder"
require_relative "ruby/source_folders"
require_relative "ruby/kind"
