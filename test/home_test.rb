require_relative "test_helper"

class HomeTest < Minitest::Test
  def test_hero
    hero = page("index.html").at_css(".hero")
    assert_equal "A personal computing revolution for AI.", hero.at_css("h1").text.strip.gsub(/\s+/, " ")
    assert_equal "personal computing revolution", hero.at_css("h1 em").text.strip
    refute_includes hero.text, "A research center based at"
    assert hero.at_css("svg[aria-hidden='true']")
  end

  def test_hero_partner_logos
    logos = page("index.html").css(".hero .partner-logos img")
    assert_equal ["Carnegie Mellon University", "Arizona State University", "University of Vermont", "Community Forge"],
      logos.map { |i| i["alt"] }
    logos.each { |i| assert File.exist?(File.join(SITE, i["src"])), i["src"] }
  end

  def test_mission_statement
    m = page("index.html").css(".home-body section").first.text.gsub(/\s+/, " ")
    assert_includes m, "Today’s AI runs like the mainframes of the 1960s."
    assert_includes m, "hospitals, schools, businesses, and governments"
    assert_includes m, "develop the fundamentals needed for a locally-owned AI future."
    refute_includes m, "Constellation Kit"
  end

  def test_research_directions
    titles = page("index.html").css(".thrust h3").map { |h| h.text.strip }
    assert_equal ["Software anyone can build", "Small, private models", "Hardware for local use", "Energy and the grid"], titles
  end

  def test_research_direction_descriptions
    texts = page("index.html").css(".thrust p").map { |n| n.text.strip }
    assert_equal ["Non-experts should be able to build, adapt, secure, and maintain their own AI software.",
      "Models should be designed with local adaptation in mind, while building in privacy and safety by design.",
      "Hardware should optimize for small-scale inference models with bursty usage at the edge.",
      "Local AI operators should partner with regional utilities to distribute AI’s costs and benefits."], texts
  end

  def test_partners_row
    t = page("index.html").at_css(".partners").text
    ["Carnegie Mellon University", "Arizona State University", "University of Vermont", "Community Forge"].each { |p| assert_includes t, p }
  end

  def test_forbidden_words_absent_sitewide
    Dir.glob(File.join(SITE, "*.html")).each do |f|
      body = Nokogiri::HTML(File.read(f)).at_css("body")
      body.css(".bibliography").remove # paper titles/abstracts are third-party text
      refute_match(/NSF|Expedition|\bProject\b/, body.text, f)
    end
  end

  def test_no_people_strip_on_home
    assert_nil page("index.html").at_css(".people-grid")
  end
end
