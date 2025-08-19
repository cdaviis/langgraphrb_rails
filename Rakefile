require "bundler/gem_tasks"
require "rake/testtask"

Rake::TestTask.new(:minitest) do |t|
  t.libs << "test"
  t.libs << "lib"
  t.test_files = FileList["test/**/*_test.rb"]
end

begin
  require 'rspec/core/rake_task'
  RSpec::Core::RakeTask.new(:spec) do |t|
    t.pattern = 'spec/**/*_spec.rb'
  end

  # Run both test suites
  task :test => [:minitest, :spec]
rescue LoadError
  # RSpec not available, just use Minitest
  task :test => :minitest
end

task default: :test
