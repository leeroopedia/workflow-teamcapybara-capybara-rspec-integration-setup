#!/usr/bin/env ruby
# frozen_string_literal: true

# Generates an example feature spec in the target project.
#
# Usage:
#   ruby scripts/generate_example_spec.rb --project-dir /path/to/app
#   ruby scripts/generate_example_spec.rb --project-dir . --name login
#   ruby scripts/generate_example_spec.rb --help

require "optparse"

$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))
require "capybara_rspec_setup"

options = {
  project_dir: Dir.pwd,
  spec_name: "homepage"
}

OptionParser.new do |opts|
  opts.banner = <<~BANNER
    Generate Example Feature Spec

    Creates a sample Capybara feature spec demonstrating the DSL.

    Usage: ruby scripts/generate_example_spec.rb [options]

  BANNER

  opts.on("--project-dir DIR", "Target project directory (default: current directory)") do |dir|
    options[:project_dir] = File.expand_path(dir)
  end

  opts.on("--name NAME", "Spec file name (default: homepage)") do |name|
    options[:spec_name] = name
  end

  opts.on("-h", "--help", "Show this help") do
    puts opts
    exit
  end
end.parse!

generator = CapybaraRspecSetup::Generators::FeatureSpecGenerator.new(
  project_dir: options[:project_dir],
  spec_name: options[:spec_name]
)

generator.generate
puts "Example spec generated. Run with: bundle exec rspec spec/features/#{options[:spec_name]}_spec.rb"
