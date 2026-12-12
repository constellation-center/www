require_relative "test_helper"

class PapersTest < Minitest::Test
  def doc = @doc ||= page("papers.html")
  def entries = doc.css("ul.bibliography > li, ol.bibliography > li")
  def entry_li(key) = doc.at_css("[id='#{key}']")&.ancestors("li")&.first
  def bib = BibTeX.open(File.join(ROOT, "_bibliography/papers.bib"))

  def test_intro_and_count
    assert_includes doc.at_css("main").text, "Selected prior work by Center investigators."
    assert_equal 27, entries.size
  end

  def test_papers_nav_is_active
    assert_equal "Papers", doc.at_css("header nav a.active").text.strip
  end

  AREAS = { "software" => "Software: AI tools anyone can build", "models" => "Models: Small, Private, and Secure",
            "hardware" => "Hardware: Edge-first chips for energy efficient small models", "energy" => "Energy: Distribution over centralization" }

  def test_grouped_by_area_in_home_page_order
    assert_equal AREAS.values, doc.css("main h2").map { |h| h.text.strip }
  end

  def test_every_entry_appears_once_under_its_area
    keys = doc.css(".bibliography > li [id]").map { |n| n["id"] }.select { |k| bib.key?(k) }
    assert_equal bib.map(&:key).sort, keys.sort
    bib.each do |e|
      assert AREAS.key?(e[:area].to_s), "#{e.key} has no valid area"
      section = entry_li(e.key).ancestors("section").first
      assert_equal AREAS[e[:area].to_s], section.at_css("h2").text.strip, e.key
    end
  end

  def test_newest_first_within_each_area
    doc.css("main section").each do |sec|
      years = sec.css(".bibliography > li [id]").map { |n| bib[n["id"]]&.year.to_i }.compact.reject(&:zero?)
      assert_equal years.sort.reverse, years, sec.at_css("h2").text
    end
  end

  def test_no_bold_author_names
    assert_empty doc.css(".bibliography b, .bibliography strong").reject { |n| n.ancestors("details").any? }
  end

  def test_pdf_link_iff_file_exists
    bib.each do |e|
      li = entry_li(e.key)
      refute_nil li, e.key
      pdf = li.css("a").find { |a| a.text.strip == "pdf" }
      assert_equal File.exist?(File.join(ROOT, "papers/#{e.key}.pdf")), !pdf.nil?, e.key
      assert File.exist?(File.join(SITE, pdf["href"])), pdf["href"] if pdf
    end
  end

  def test_pigasus_has_code_and_press
    li = entry_li("zhao-osdi20")
    assert li.css("a").any? { |a| a.text.strip == "code" && a["href"] == "https://github.com/cmu-snap/pigasus" }
    assert_includes li.text, "Press Coverage"
  end

  def test_no_latex_residue_in_references
    entries.each do |li|
      t = li.dup.tap { |n| n.css("details").remove }.text
      refute_match(/[{}\\~]/, t, t.strip[0, 100])
    end
  end

  def test_multiword_surnames_render_correctly
    refs = doc.css(".bibliography > li").map { |li| li.dup.tap { |n| n.css("details").remove }.text }.join(" ")
    assert refs.include?("Le Goues, C."), "Le Goues rendered incorrectly"
    refute refs.include?("Goues, C. L."), "Le Goues split into Goues, C. L."
  end

  def test_optional_fields_absent_render_nothing
    entries.each do |li|
      li.css("a").each { |a| refute_empty a["href"].to_s.strip, li.text.strip[0, 60] }
      li.css("details").each do |d|
        refute_empty d.at_css(".bib-detail").text.sub(/\A\s*(Abstract|BibTeX):/, "").strip, li.text.strip[0, 60]
      end
    end
  end
end
