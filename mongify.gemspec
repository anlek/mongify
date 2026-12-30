$:.push File.expand_path("../lib", __FILE__)
require "mongify/version"

Gem::Specification.new do |s|
  s.name        = "mongify"
  s.version     = Mongify::VERSION
  s.platform    = Gem::Platform::RUBY
  s.authors     = ["Andrew Kalek"]
  s.email       = ["andrew.kalek@anlek.com"]
  s.homepage    = "http://mongify.com"
  s.license     = "MIT"
  s.summary     = %q{Translate your SQL data to MongoDB with ease}
  s.description = %q{Mongify allows you to map your sql data into a mongodb document database with a simple DSL.}
  s.required_ruby_version = ">= 3.2"

  s.add_runtime_dependency('activerecord', ">= 8.1.4.1", "< 9.0")
  s.add_runtime_dependency('activesupport', ">= 8.1.4.1", "< 9.0")
  s.add_runtime_dependency('concurrent-ruby', "~> 1.3", ">= 1.3.7")
  s.add_runtime_dependency('mongo', "~> 2.19")
  s.add_runtime_dependency('highline', '>= 1.7.8', '< 4.0')
  s.add_runtime_dependency('abbrev', '~> 0.1')  # Required for Ruby 3.4+ (removed from stdlib)


  s.add_development_dependency('rspec', '~> 3.0')
  s.add_development_dependency('rspec-collection_matchers', '~> 1.0')
  s.add_development_dependency('cucumber', '>= 9.0', '< 11.0')
  s.add_development_dependency('mocha', '>= 0.9.8', '< 4.0')
  s.add_development_dependency('yard', '~> 0.9.11')
  s.add_development_dependency('sqlite3', '>= 2.10.2', '< 3.0')
  s.add_development_dependency('pg', '>= 0.17', '< 2.0')
  s.add_development_dependency('mysql2', '>= 0.4.10', '< 1.0')
  s.add_development_dependency('watchr', '>= 0.6', '< 1.0')
  s.add_development_dependency('rake', '~> 13.0')
  s.add_development_dependency('jazz_fingers', '~> 6.0')

  s.files         = `git ls-files`.split("\n")
  s.test_files    = `git ls-files -- {test,spec,features}/*`.split("\n")
  s.executables   = `git ls-files -- bin/*`.split("\n").map{ |f| File.basename(f) }
  s.require_paths = ["lib"]

  s.extra_rdoc_files = [
    "CHANGELOG.md",
    "README.rdoc"
  ]
  s.rdoc_options = ["--title", "Mongify -- SQL db to Mongo db converter", "--main", "README", "--line-numbers", "--inline-source"]
end
