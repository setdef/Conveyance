# frozen_string_literal: true

module Moves
  # The projects that mise.moves.toml pins, which mise downloads for this check alone.
  module Downloads
    # The folder of each of +names+ by its name, where mise put it.
    def self.folders(names)
      names.to_h do |name|
        folder = IO.popen({ "MISE_ENV" => "moves" }, ["mise", "where", "http:#{name}"], err: File::NULL, &:read).chomp
        raise ArgumentError, "#{name} isn't installed. Run MISE_ENV=moves mise install" if folder.empty?

        [name, folder]
      end
    end
  end
end
