require "spec_helper"
require "open3"
require "fileutils"
require "tmpdir"

describe "buildcurl recipes" do
  it "builds every recipe without calling another compiler" do
    recipes = Dir[File.expand_path("../../images/buildcurl/recipes/*", __dir__)]

    expect(recipes).not_to be_empty
    recipes.each do |recipe|
      expect(File.read(recipe)).not_to match(/buildcurl|BUILDCURL_URL/), recipe
    end
  end

  it "declares each image target in its own Dockerfile" do
    targets, status = Open3.capture2e(File.expand_path("../../images/targets", __dir__))

    expect(status).to be_success
    expect(targets.lines(chomp: true)).to include("sles:15", "ubuntu:24.04")
    targets.lines(chomp: true).each do |target|
      dockerfile = File.expand_path("../../images/#{target.tr(':', '/')}/Dockerfile", __dir__)
      expect(File.read(dockerfile)).to include(%(ENV TARGET="#{target}"))
    end
  end

  describe "fetch" do
    # A copy of fetch next to a compiler that records how it was called.
    let(:root) do
      Dir.mktmpdir.tap do |dir|
        FileUtils.cp(File.expand_path("../../images/buildcurl/fetch", __dir__), dir)
        FileUtils.mkdir_p(File.join(dir, "recipes"))
        File.write(File.join(dir, "recipes", "ruby"), "")
        File.write(File.join(dir, "compile"), <<~SH)
          #!/usr/bin/env bash
          echo "$*" >> "#{dir}/calls"
          echo archive | gzip
        SH
        FileUtils.chmod(0o755, File.join(dir, "compile"))
      end
    end
    let(:cache) { Dir.mktmpdir }

    def fetch(*arguments)
      Open3.capture3({ "PKGR_TOOLCHAIN_CACHE" => cache }, File.join(root, "fetch"), *arguments)
    end

    it "compiles a curl-style request once and then serves it from the cache" do
      request = %w[-L --get --fail --retry 3 http://localhost/ -d recipe=ruby -d version=3.3.10 -d target=ubuntu:24.04 -s -o -]

      first, _, status = fetch(*request)
      expect(status).to be_success
      second, stderr, status = fetch(*request)
      expect(status).to be_success

      expect(second).to eq(first)
      expect(stderr).to include("Using cached ruby 3.3.10")
      expect(File.readlines(File.join(root, "calls"), chomp: true))
        .to eq(["ruby --version=3.3.10 --target=ubuntu:24.04 --prefix=/usr/local"])
    end

    it "reads the request from the URL and writes the archive to a file" do
      output = File.join(Dir.mktmpdir, "ruby.tgz")

      _, _, status = fetch("--silent", "-o", output, "buildcurl.com?recipe=ruby&version=3.4.9&target=el:9&prefix=/app/vendor/ruby")

      expect(status).to be_success
      expect(File.size(output)).to be > 0
      expect(File.read(File.join(root, "calls")).chomp)
        .to eq("ruby --version=3.4.9 --target=el:9 --prefix=/app/vendor/ruby")
    end

    it "rejects a request without a recipe" do
      _, stderr, status = fetch("http://localhost/", "-d", "target=el:9")

      expect(status.exitstatus).to eq(2)
      expect(stderr).to include("recipe and version are required")
    end
  end

  it "rejects SQLite versions that the recipe cannot build" do
    recipe = File.expand_path("../../images/buildcurl/recipes/sqlite", __dir__)
    stdout, stderr, status = Open3.capture3(
      { "VERSION" => "3.7.9", "TARGET" => "ubuntu:24.04" },
      "/bin/bash",
      recipe,
      Dir.mktmpdir
    )

    expect(status.exitstatus).to eq(2)
    expect(stdout).to be_empty
    expect(stderr).to include("Unsupported SQLite version: 3.7.9")
  end
end
