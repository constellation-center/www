require_relative "test_helper"

class PeopleTest < Minitest::Test
  EXPECTED = ["Giulia Fanti", "Olivia Hsu", "Limin Jia", "Claire Le Goues", "Heather Miller", "Amritanshu Pandey",
    "Aditi Raghunathan", "Lalitha Sankar", "Justine Sherry", "Michael Skirpan", "Virginia Smith",
    "Akshitha Sriraman", "Pat Virtue"]

  def doc = @doc ||= page("people.html")
  def cards = doc.css("section#pis .people-grid .person")
  def section_names(id) = doc.css("section##{id} .person .name").map { |n| n.text.strip }
  def name_of(c) = c.at_css(".name").text.strip

  def test_all_twelve_alphabetical
    assert_equal EXPECTED, cards.map { |c| name_of(c) }
  end

  def test_sections_and_headings
    assert_equal "People", doc.at_css("h1").text.strip
    assert_equal ["Principal Investigators", "Students", "Advisory Board"], doc.css("main section h2").map { |h| h.text.strip }
    refute_includes doc.at_css("main").text, "Principal investigators of the Constellation Center."
  end

  def test_students
    assert_equal ["Yiran Lei", "Jaylen Wang"], section_names("students")
  end

  def test_advisory_board
    assert_equal ["George Amvrosiadis", "Costa Samaras"], section_names("advisory")
    adv = doc.css("section#advisory .person")
    assert_includes adv.find { |c| c.text.include?("Samaras") }.text, "Scott Institute"
    assert_includes adv.find { |c| c.text.include?("Amvrosiadis") }.text, "Parallel Data Lab"
  end

  def test_people_nav_is_active
    assert_equal "People", page("people.html").at_css("header nav a.active").text.strip
  end

  def test_co_directors_tagged
    tagged = doc.css(".person").select { |c| c.at_css(".role-tag") }
    assert_equal ["Justine Sherry", "Akshitha Sriraman"], tagged.map { |c| name_of(c) }
    tagged.each { |c| assert_equal "Co-Director", c.at_css(".role-tag").text.strip }
  end

  def test_each_card_links_home_and_has_details
    doc.css(".person").each do |c|
      links = c.css("a[href^='http']").map { |a| a["href"] }.uniq
      assert_equal 1, links.size, c.text
      refute_empty c.at_css(".title").text.strip
      refute_empty c.at_css(".institution").text.strip
    end
  end

  def test_photos_have_alt_and_exist
    doc.css(".person img").each do |img|
      assert_equal name_of(img.ancestors(".person").first), img["alt"]
      assert File.exist?(File.join(SITE, img["src"])), img["src"]
    end
  end

  def test_heather_miller_title
    c = cards.find { |x| name_of(x) == "Heather Miller" }
    assert_includes c.at_css(".title").text, "Associate Professor"
  end

  def test_missing_photo_uses_initials
    Dir.mktmpdir do |d|
      keep = Dir.children(ROOT).reject { |f| %w[_site vendor docs .git .superpowers .jekyll-cache].include?(f) || f.end_with?(".pdf") }
      keep.each { |f| FileUtils.cp_r(File.join(ROOT, f), d) }
      File.write(File.join(d, "_data/people.yml"),
        "- name: Test Person\n  sort_name: Person, Test\n  title: Professor\n  institution: Somewhere\n  homepage: https://example.org\n")
      Dir.chdir(d) { system({ "BUNDLE_GEMFILE" => File.join(ROOT, "Gemfile") }, "bundle", "exec", "jekyll", "build", "-q", exception: true) }
      card = Nokogiri::HTML(File.read(File.join(d, "_site/people.html"))).at_css(".person")
      assert_nil card.at_css("img")
      assert_equal "TP", card.at_css(".photo--initials").text.strip
    end
  end
end
