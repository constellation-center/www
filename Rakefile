require "rake/testtask"

desc "Build the site into _site"
task :build do
  sh "bundle exec jekyll build -q"
end

Rake::TestTask.new(:run_tests) do |t|
  t.libs << "test"
  t.pattern = "test/*_test.rb"
  t.warning = false
end

desc "Build the site, then run the tests against _site"
task test: [:build, :run_tests]
task default: :test
