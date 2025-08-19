require_relative "lib/langgraphrb_rails/version"

Gem::Specification.new do |spec|
  spec.name        = "langgraphrb_rails"
  spec.version     = LanggraphrbRails::VERSION
  spec.authors     = ["Chris Davis"]
  spec.email       = ["cdaviis@example.com"]
  spec.homepage    = "https://github.com/cdaviis/langgraphrb_rails"
  spec.summary     = "Rails integration for the langgraph_rb gem"
  spec.description = "Provides Rails generators and configuration for integrating langgraph_rb into Rails applications"
  spec.license     = "MIT"
  
  # Use distinct URIs for different metadata keys to avoid warnings
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "#{spec.homepage}/tree/main"
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["documentation_uri"] = "#{spec.homepage}/blob/main/README.md"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  spec.required_ruby_version = ">= 3.0.0"
  
  # Runtime dependencies with proper version constraints
  spec.add_dependency "rails", ">= #{LanggraphrbRails::RAILS_MIN_VERSION}", "<= #{LanggraphrbRails::RAILS_MAX_VERSION}"
  spec.add_dependency "langgraph_rb", "~> 0.1", ">= #{LanggraphrbRails::LANGGRAPH_RB_MIN_VERSION}"
  spec.add_dependency "redis", "~> 4.0"
  spec.add_dependency "redcarpet", "~> 3.5", ">= 3.5.0"
  
  # Development dependencies with proper version constraints
  spec.add_development_dependency "sqlite3", "~> 1.4"
  spec.add_development_dependency "rspec-rails", "~> 5.0"
  spec.add_development_dependency "rspec-mocks", "~> 3.10"
end
