require "tmpdir"
require "fileutils"
require_relative "../../script/buildpack_refs"

describe BuildpackRefs do
  let(:ruby) { described_class.find("ruby") }
  let(:nodejs) { described_class.find("nodejs") }

  around do |example|
    Dir.mktmpdir do |directory|
      @directory = directory
      File.write(File.join(directory, "ubuntu-24.04"), <<~LIST)
        https://github.com/pkgr/heroku-buildpack-ruby.git#v356-1
        https://github.com/pkgr/heroku-buildpack-python#v221-1
        https://github.com/heroku/heroku-buildpack-nodejs.git#v375
        https://github.com/kr/heroku-buildpack-go.git
      LIST
      File.write(File.join(directory, "debian-9"), <<~LIST)
        https://github.com/heroku/heroku-buildpack-ruby.git,CURL_CONNECT_TIMEOUT=60,CURL_TIMEOUT=300
        https://github.com/heroku/heroku-buildpack-nodejs.git#v375,FOO=bar
      LIST
      example.run
    end
  end

  it "picks the newest release numerically, ignoring other refs" do
    expect(described_class.latest(ruby, %w[master v99-1 v356-1 v356-2 v361-1 v1000 sync-fetch])).to eq("v361-1")
    expect(described_class.latest(nodejs, %w[v99 v375 v384 v384-rc1 latest])).to eq("v384")
    expect(described_class.latest(ruby, %w[master])).to be_nil
  end

  it "reads the refs pinned across the target files" do
    expect(described_class.current_refs(ruby, @directory)).to eq(%w[v356-1])
    expect(described_class.current_refs(nodejs, @directory)).to eq(%w[v375])
  end

  it "updates every target file and keeps options and other lines" do
    changed = described_class.update(nodejs, @directory, "v384")

    expect(changed.map { |file| File.basename(file) }).to eq(%w[debian-9 ubuntu-24.04])
    expect(File.read(File.join(@directory, "debian-9"))).to eq(<<~LIST)
      https://github.com/heroku/heroku-buildpack-ruby.git,CURL_CONNECT_TIMEOUT=60,CURL_TIMEOUT=300
      https://github.com/heroku/heroku-buildpack-nodejs.git#v384,FOO=bar
    LIST
    expect(File.read(File.join(@directory, "ubuntu-24.04")).lines[0..1].join).to eq(<<~LIST)
      https://github.com/pkgr/heroku-buildpack-ruby.git#v356-1
      https://github.com/pkgr/heroku-buildpack-python#v221-1
    LIST
  end

  it "never moves a reference backwards" do
    expect(described_class.update(ruby, @directory, "v300-1")).to be_empty
    expect(described_class.newer?(ruby, "v356-2", "v356-1")).to be(true)
    expect(described_class.newer?(ruby, "v356-1", "v356-1")).to be(false)
  end

  it "reports the Node versions an inventory no longer lists" do
    inventory = %(version = "24.13.0"\nversion = "22.1.0"\n)
    expect(described_class.missing_node_versions(nodejs, inventory)).to eq(%w[16.18.1])
    expect(described_class.missing_node_versions(ruby, inventory)).to be_empty
  end

  it "tells whether a fork branch calls the image's own compiler" do
    expect(described_class.uses_image_compiler?(%(File.executable?("/opt/pkgr/buildcurl/fetch")))).to be(true)
    expect(described_class.uses_image_compiler?(%(curl -L buildcurl.com))).to be(false)
  end
end
