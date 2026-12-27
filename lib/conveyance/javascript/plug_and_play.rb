# frozen_string_literal: true

module Conveyance
  class JavaScript
    class PlugAndPlay < Data.define(:file)
      # SPDX-SnippetBegin
      # SPDX-License-Identifier: BSD-2-Clause
      # SPDX-SnippetCopyrightText: 2016-present Yarn Contributors
      # SPDX-SnippetComment: What comes before the string is from src/lib.rs of pnp-rs,
      #   https://github.com/yarnpkg/pnp-rs. The port writes it in Ruby, takes only the
      #   spacing that Yarn writes, with the line ends of any system, and also takes
      #   the string. Yarn 4 writes the first, and the versions before it the second.
      INLINE = /(?:const RAW_RUNTIME_STATE =\s+|hydrateRuntimeState\(JSON\.parse\()'(?<json>[^'\\]*+(?:\\.[^'\\]*+)*+)'/m
      # SPDX-SnippetEnd

      private_constant :INLINE

      def typescript_of(project) = PackageTable.from(json, folder: File.dirname(file)).typescript_of(project)

      private def json = File.file?(apart) ? File.read(apart, encoding: Encoding::UTF_8) : inline

      # Where Yarn puts the table when a project has it not write one inline.
      private def apart = File.join(File.dirname(file), ".pnp.data.json")

      private def inline
        json = File.read(file, encoding: Encoding::UTF_8)[INLINE, :json]
        raise Unready, "Conveyance doesn't run #{file}, and can't read in it where TypeScript is. Have your package manager put the project's packages in a node_modules folder instead" unless json

        json.gsub(/\\(.)/m, '\1')
      end
    end
  end
end
