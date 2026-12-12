require_relative "test_helper"

class LayoutTest < Minitest::Test
  def test_no_root_pdfs_in_site
    assert_empty Dir.glob(File.join(SITE, "*.pdf"))
    refute Dir.exist?(File.join(SITE, "docs"))
    refute Dir.exist?(File.join(SITE, "test"))
  end

  def test_nav_has_exactly_three_links
    links = page("index.html").css("header nav a").map { |a| [a.text.strip, a["href"]] }
    assert_equal [["Home", "/"], ["Papers", "/papers.html"], ["People", "/people.html"]], links
  end

  def test_home_nav_is_active
    assert_equal "Home", page("index.html").at_css("header nav a.active").text.strip
  end

  def test_header_brand
    h = page("index.html").at_css("header")
    assert_includes h.text, "Carnegie Mellon University"
    assert_includes h.text, "Constellation Center"
  end

  def test_footer
    assert_includes page("index.html").at_css("footer").text,
      "Constellation Center · Carnegie Mellon University · Pittsburgh, PA"
  end

  def test_any_root_pdf_is_never_published
    Dir.mktmpdir do |d|
      keep = Dir.children(ROOT).reject { |f| %w[_site vendor docs .git .superpowers .jekyll-cache].include?(f) || f.end_with?(".pdf") }
      keep.each { |f| FileUtils.cp_r(File.join(ROOT, f), d) }
      File.write(File.join(d, "some-private-draft.pdf"), "%PDF-1.4 dummy")
      Dir.chdir(d) { system({ "BUNDLE_GEMFILE" => File.join(ROOT, "Gemfile") }, "bundle", "exec", "jekyll", "build", "-q", exception: true) }
      refute File.exist?(File.join(d, "_site/some-private-draft.pdf")), "root-level PDF was published"
      refute_empty Dir.glob(File.join(d, "_site/papers/*.pdf")), "paper PDFs must still be published"
    end
  end

  def test_links_respect_baseurl
    Dir.mktmpdir do |d|
      Dir.chdir(ROOT) { system("bundle", "exec", "jekyll", "build", "--baseurl", "/www", "-d", d, "-q", exception: true) }
      doc = Nokogiri::HTML(File.read(File.join(d, "index.html")))
      refs = doc.css("link[href], script[src], header a[href], .partner-logos img").map { |n| n["href"] || n["src"] }
      people = Nokogiri::HTML(File.read(File.join(d, "people.html")))
      refs += people.css(".person img").map { |n| n["src"] }
      papers = Nokogiri::HTML(File.read(File.join(d, "papers.html")))
      refs += papers.css(".bib-actions a").select { |a| a.text.strip == "pdf" }.map { |a| a["href"] }
      refute_empty refs
      refs.reject { |r| r.start_with?("http") }.each { |r| assert r.start_with?("/www/"), r }
    end
  end
end
