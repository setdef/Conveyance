# frozen_string_literal: true

require "bundler"
require "logger"
require "rbs"
require "stringio"
require_relative "project"
require_relative "ruby_comments"

module Moves
  # The gems of Gemfile.lock as projects, since `bundle install` puts them on every
  # computer that has this check, and Gemfile.lock pins each by its checksum. The
  # signatures are what RBS makes from the text of the files, without a comment, and
  # no code of a gem is run.
  class Gems
    FORMS = %w[written markdown].freeze

    # A file with more bytes than this was written by a program. Such files take most
    # of the time, and their comments repeat.
    LARGEST = 200_000

    def self.installed = Bundler.load.specs.reject { |spec| spec.name == "conveyance" }.sort_by(&:name).to_h { |spec| [spec.full_name, spec.full_gem_path] }

    # +folders+ has the folder of each gem by its name.
    def initialize(folders = self.class.installed)
      @folders = folders
    end

    def projects
      @folders.flat_map do |name, folder|
        files = Dir.glob("lib/**/*.rb", base: folder).sort.reject { |path| File.size(File.join(folder, path)) > LARGEST }.to_h { |path| [path, File.read(File.join(folder, path), encoding: Encoding::UTF_8)] }
        readable = files.select { |_path, text| text.valid_encoding? }
        signatures = readable.to_h { |path, text| [path.sub(%r{\Alib/(.+)\z}, 'sig/\1s'), signature(text)] }
        next [] if readable.empty?

        FORMS.map { |form| Project.new(name:, files: { **readable, **signatures }, kind: ["rdoc", "--as=#{form}"], language: RubyComments) }
      end
    end

    private def signature(text)
      RBS.logger.level = Logger::FATAL
      prototype = RBS::Prototype::RB.new
      prototype.parse(text)
      written = StringIO.new.tap { |out| RBS::Writer.new(out:).write(prototype.decls) }.string
      written.lines.grep_v(RubyComments::LINE).join
    rescue NoMethodError
      # RBS 4.4.0 can't make a signature of a few files, whose comments then have no
      # declaration.
      ""
    end
  end
end
