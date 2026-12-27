# frozen_string_literal: true

# An environment with nothing of the computer's, so that nothing on it can
# stand in for what an app lacks.
module Environment
  # What Windows' own programs can't do without, and RubyGems there, which
  # looks for its settings under ProgramData.
  SYSTEM = %w[SystemRoot SystemDrive ComSpec TEMP TMP ProgramData ALLUSERSPROFILE].freeze

  # +path+ lists the folders on PATH, and +home+ is the folder that programs
  # take for the person's.
  def self.cleared(home:, path: [], inherited: ENV)
    system = inherited["SystemRoot"]
    folders = system ? [*path, File.join(system, "System32")] : path
    { "PATH" => folders.join(system ? ";" : ":"), "HOME" => home, "USERPROFILE" => home, **inherited.slice(*SYSTEM) }
  end

  # +environment+ with +folder+ on its PATH too. Node.js on Windows stops as it
  # starts without SystemRoot, which every program there has.
  def self.adding(folder, environment, inherited: ENV)
    path = [environment.fetch("PATH"), folder].join(File::PATH_SEPARATOR)
    { **inherited.slice(*SYSTEM), **environment, "PATH" => path }
  end

  # The file that a shell would run for +name+.
  def self.program(name, path: ENV.fetch("PATH"), extensions: ["", ".exe", ".cmd"])
    candidates = path.split(File::PATH_SEPARATOR).product(extensions).map { |folder, extension| File.join(folder, "#{name}#{extension}") }
    candidates.find { |file| File.file?(file) } || raise(KeyError, "no #{name} on PATH")
  end
end
