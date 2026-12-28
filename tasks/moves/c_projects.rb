# frozen_string_literal: true

require_relative "c_comments"
require_relative "project"
require_relative "recorded"

module Moves
  # Published C and C++ projects, with the comments where their authors wrote them.
  # A move has to take those that the record of each project lists, to where it lists
  # them. No code of a project runs.
  class CProjects
    # KeePassXC has Qt, classes that others derive from, templates, namespaces,
    # overloads, and code below #if. Tiled has deep hierarchies of classes. libusb is
    # in C, with macros and code for several systems.
    NAMES = %w[keepassxc libusb tiled].freeze

    # What Conveyance reads: C and C++ files, a Doxyfile, and what makes a folder the
    # root of a project.
    FILES = %r{\.(?:c|cc|cpp|cxx|c\+\+|h|hh|hpp|hxx|h\+\+)\z|doxyfile[^/]*\z|\A(?:CMakeLists\.txt|configure\.ac|meson\.build|Makefile)\z}i

    # Where a record of each project is, and where a run writes what it found.
    RECORDS = File.join(__dir__, "recorded")
    FOUND = File.expand_path("../../tmp/moves", __dir__)

    # +folders+ has the folder of each project by its name, whose last part is its
    # version.
    def initialize(folders, records: RECORDS, found: FOUND)
      @folders = folders
      @records = records
      @found = found
    end

    def projects
      @folders.map do |name, folder|
        list = "#{name}.txt"
        origin = Recorded.new(file: File.join(@records, list), found: File.join(@found, list))
        Project.new(name: "#{name} #{File.basename(folder)}", files: files(folder), kind: ["doxygen"], language: CComments, origin:)
      end
    end

    private def files(folder)
      paths = Dir.glob("**/*", base: folder).grep(FILES).sort.select { |path| File.file?(File.join(folder, path)) }
      paths.to_h { |path| [path, File.binread(File.join(folder, path)).force_encoding(Encoding::UTF_8)] }
    end
  end
end
