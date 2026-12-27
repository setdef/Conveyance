# frozen_string_literal: true

require "digest"
require "json"
require "rubygems/package"
require "zlib"

# A registry on this computer that has the packages of a list of .tgz files,
# so that npm can be asked for a package by its name, and choose among the
# packages of each platform, with nothing published.
class NpmRegistry
  SERVER = File.join(__dir__, "npm_registry.cjs")

  def initialize(files)
    @files = files
  end

  # The package.json of each file.
  def manifests = @files.to_h { |file| [file, manifest(file)] }

  # Runs the registry with +node+, keeping what it serves in +folder+, and
  # yields its URL.
  def serve(node:, folder:)
    routes = File.join(folder, "routes.json")
    File.write(routes, "{}")
    IO.popen([node, SERVER, routes], "r+") do |server|
      url = "http://127.0.0.1:#{Integer(server.gets)}/"
      File.write(routes, JSON.generate(routes_at(url, folder)))
      yield url
    end
  end

  private def routes_at(url, folder)
    manifests.each_with_object({}) do |(file, manifest), routes|
      name = manifest.fetch("name")
      tarball = "-/#{File.basename(file)}"
      routes[tarball] = File.expand_path(file)
      routes[name] = File.join(folder, "#{File.basename(file)}.json")
      File.write(routes[name], JSON.generate(packument(manifest, "#{url}#{tarball}", File.binread(file))))
    end
  end

  # What a registry says of a package that has one version.
  private def packument(manifest, tarball, bytes)
    version = manifest.fetch("version")
    dist = { "tarball" => tarball, "integrity" => "sha512-#{Digest::SHA512.base64digest(bytes)}" }
    { "name" => manifest.fetch("name"), "dist-tags" => { "latest" => version }, "versions" => { version => manifest.merge("dist" => dist) } }
  end

  private def manifest(file)
    File.open(file, "rb") do |stream|
      tar = Gem::Package::TarReader.new(Zlib::GzipReader.new(stream))
      entry = tar.find { |each| each.full_name == "package/package.json" } || raise(ArgumentError, "#{file} has no package.json")
      JSON.parse(entry.read)
    end
  end
end
