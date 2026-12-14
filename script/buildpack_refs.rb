# frozen_string_literal: true

# Finds the newest release of each buildpack pkgr pins in data/buildpacks/*
# and rewrites every target file to it.
module BuildpackRefs
  Buildpack = Struct.new(:name, :repository, :ref_kind, :ref_pattern, :required_node_versions, :compiler_file, keyword_init: true) do
    def remote
      "https://github.com/#{repository}.git"
    end

    # Matches a pinned line for this buildpack, whatever the URL spelling.
    def line_pattern
      %r{\A(?<url>https://github\.com/#{Regexp.escape(repository)}(?:\.git)?)#(?<ref>[^,\s]+)(?<rest>.*)\z}
    end
  end

  BUILDPACKS = [
    # Forks: a branch per upstream release, named <upstream tag>-<revision>.
    # compiler_file is where the branch must call the image's own compiler.
    Buildpack.new(name: "ruby", repository: "pkgr/heroku-buildpack-ruby", ref_kind: :heads, ref_pattern: /\Av(\d+)-(\d+)\z/,
                  compiler_file: "lib/language_pack/fetcher.rb"),
    Buildpack.new(name: "python", repository: "pkgr/heroku-buildpack-python", ref_kind: :heads, ref_pattern: /\Av(\d+)-(\d+)\z/,
                  compiler_file: "bin/download-python-runtime"),
    # Upstream, pinned to a release tag. Applications still ask for these Node versions.
    Buildpack.new(name: "nodejs", repository: "heroku/heroku-buildpack-nodejs", ref_kind: :tags, ref_pattern: /\Av(\d+)\z/,
                  required_node_versions: %w[24.13.0 16.18.1])
  ].freeze

  IMAGE_COMPILER = "/opt/pkgr/buildcurl/fetch"

  module_function

  def find(name)
    BUILDPACKS.find { |buildpack| buildpack.name == name } or raise ArgumentError, "Unknown buildpack: #{name}"
  end

  # refs: the names `git ls-remote` returned. Returns the newest matching one.
  def latest(buildpack, refs)
    refs.select { |ref| buildpack.ref_pattern.match?(ref) }
        .max_by { |ref| buildpack.ref_pattern.match(ref).captures.map(&:to_i) }
  end

  def newer?(buildpack, candidate, current)
    version = ->(ref) { buildpack.ref_pattern.match(ref)&.captures&.map(&:to_i) }
    return false unless version.(candidate) && version.(current)

    (version.(candidate) <=> version.(current)) == 1
  end

  # The refs currently pinned for the buildpack, across every target file.
  def current_refs(buildpack, directory)
    each_pinned_line(buildpack, directory).map { |_file, match| match[:ref] }.uniq.sort
  end

  # Rewrites every target file. Returns the files it changed.
  def update(buildpack, directory, new_ref)
    Dir.glob(File.join(directory, "*")).sort.select do |file|
      lines = File.readlines(file)
      updated = lines.map do |line|
        match = buildpack.line_pattern.match(line.chomp)
        next line unless match && buildpack.ref_pattern.match?(match[:ref]) && newer?(buildpack, new_ref, match[:ref])

        "#{match[:url]}##{new_ref}#{match[:rest]}#{line[/\R\z/]}"
      end
      next false if updated == lines

      File.write(file, updated.join)
      true
    end
  end

  # inventory: the text of the Node buildpack's inventory/node.toml.
  def missing_node_versions(buildpack, inventory)
    Array(buildpack.required_node_versions).reject { |version| inventory.include?(%(version = "#{version}")) }
  end

  # content: the text of the buildpack's compiler_file at the candidate ref.
  def uses_image_compiler?(content)
    content.include?(IMAGE_COMPILER)
  end

  def each_pinned_line(buildpack, directory)
    Dir.glob(File.join(directory, "*")).sort.flat_map do |file|
      File.readlines(file, chomp: true).filter_map do |line|
        match = buildpack.line_pattern.match(line)
        [file, match] if match && buildpack.ref_pattern.match?(match[:ref])
      end
    end
  end
end
