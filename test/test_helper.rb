require "minitest/autorun"
require "nokogiri"
require "bibtex"
require "tmpdir"
require "fileutils"

SITE = File.expand_path("../_site", __dir__)
ROOT = File.expand_path("..", __dir__)

module SiteHelpers
  def page(path)
    Nokogiri::HTML(File.read(File.join(SITE, path)))
  end
end

class Minitest::Test
  include SiteHelpers
end
