# frozen_string_literal: true

# Checks the HTML that the site builds.
RSpec.describe "built pages" do
  before(:all) do
    # Middleman reads source files as US-ASCII without a UTF-8 locale.
    built = system({"LANG" => "en_US.UTF-8"}, "bundle exec middleman build", out: File::NULL)
    raise "middleman build failed" unless built
  end

  it "name freelance clients on the compact resume, which hides responsibilities" do
    compact = File.read("build/resume/compact/index.html", encoding: "UTF-8")
    full = File.read("build/resume/index.html", encoding: "UTF-8")

    expect(compact).to include("Clients include")
    expect(full).not_to include("Clients include")
  end

  it "include the personal statement on both resumes" do
    ["build/resume/index.html", "build/resume/compact/index.html"].each do |path|
      expect(File.read(path, encoding: "UTF-8")).to include("Technology leader with")
    end
  end

  it "leave out skill ranges with no skills" do
    compact = File.read("build/resume/compact/index.html", encoding: "UTF-8")

    expect(compact).not_to match(%r{years experience:\s*</strong>\s*</p>})
  end

  it "have one doctype and head each" do
    paths = Dir.glob("build/**/*.html")
    repeated = paths.reject do |path|
      html = File.read(path, encoding: "UTF-8")
      html.scan("<!DOCTYPE").size == 1 && html.scan("<head>").size == 1
    end

    expect(paths).not_to be_empty
    expect(repeated).to eq([])
  end
end
