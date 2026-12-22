require File.expand_path('../lib/active_admin/version', __dir__)

Gem::Specification.new do |s|
  s.name          = 'activeadmin-dsl'
  s.license       = 'MIT'
  s.version       = ActiveAdmin::VERSION
  s.homepage      = 'http://activeadmin.org'
  s.authors       = ['Piers Chambers, Greg Bell']
  s.email         = ['piers@varyonic.com']
  s.description   = 'The registration DSL for Active Admin: ActiveAdmin.register blocks.'
  s.summary       = 'The registration DSL for Active Admin.'

  s.files         = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject { |f| f.match(%r{^spec/}) }
  end

  s.metadata = {
    "bug_tracker_uri" => "https://github.com/varyonic/activeadmin-rails/issues",
    "changelog_uri" => "https://github.com/varyonic/activeadmin-rails/blob/main/CHANGELOG.md",
    "source_code_uri" => "https://github.com/varyonic/activeadmin-rails/tree/main/activeadmin-dsl",
  }

  s.required_ruby_version = '>= 3.2'

  # Loaded by activeadmin-rails, which depends on this gem. No reverse
  # dependency is declared, to avoid a circular dependency.
end
