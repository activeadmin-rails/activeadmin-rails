# Build, install and release activeadmin-dsl together with activeadmin-rails.
# bundler/gem_tasks (in the Rakefile) defines the activeadmin-rails tasks;
# the activeadmin-dsl tasks run first, as activeadmin-rails depends on it.
require 'bundler/gem_helper'

namespace :dsl do
  Bundler::GemHelper.new(File.expand_path('../activeadmin-dsl', __dir__), 'activeadmin-dsl').install
end

task build:                  'dsl:build'
task install:                'dsl:install'
task 'install:local':        'dsl:install:local'
task 'release:rubygem_push': 'dsl:release:rubygem_push'

# Release both gems with `rake release`, which tags the shared version once.
Rake::Task['dsl:release'].clear_comments
