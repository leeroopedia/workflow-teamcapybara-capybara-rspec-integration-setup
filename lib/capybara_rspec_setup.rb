# frozen_string_literal: true

require_relative "capybara_rspec_setup/version"
require_relative "capybara_rspec_setup/configuration/driver_config"
require_relative "capybara_rspec_setup/configuration/server_config"
require_relative "capybara_rspec_setup/configuration/capybara_configurator"
require_relative "capybara_rspec_setup/generators/gemfile_generator"
require_relative "capybara_rspec_setup/generators/spec_helper_generator"
require_relative "capybara_rspec_setup/generators/feature_spec_generator"

# Top-level module for Capybara RSpec integration setup workflow.
#
# Provides tooling to scaffold and configure Capybara with RSpec
# for feature and system testing of Rack-based web applications.
module CapybaraRspecSetup
  class Error < StandardError; end

  # Entry point: runs the full setup workflow.
  #
  # @param project_dir [String] path to the target project directory
  # @param options [Hash] configuration overrides
  # @return [void]
  def self.setup(project_dir:, **options)
    config = Configuration::CapybaraConfigurator.new(**options)
    config.validate!

    puts "== Capybara RSpec Integration Setup =="
    puts "Project directory: #{project_dir}"
    puts "Driver: #{config.default_driver}"
    puts "JS Driver: #{config.javascript_driver}"
    puts

    generator = Generators::SpecHelperGenerator.new(
      project_dir: project_dir,
      config: config
    )
    generator.generate

    puts "Setup complete. See README for next steps."
  end
end
