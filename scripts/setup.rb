#!/usr/bin/env ruby
# frozen_string_literal: true

# Setup script for Capybara RSpec integration.
#
# Generates the necessary configuration files to integrate Capybara
# with an RSpec test suite for a Rack-based web application.
#
# Usage:
#   ruby scripts/setup.rb --project-dir /path/to/your/app
#   ruby scripts/setup.rb --project-dir . --driver selenium_chrome_headless
#   ruby scripts/setup.rb --help

require "optparse"
require "pathname"

$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))
require "capybara_rspec_setup"

options = {
  project_dir: Dir.pwd,
  default_driver: :rack_test,
  javascript_driver: :selenium_chrome_headless,
  server: :puma,
  default_max_wait_time: 2,
  rails_app: true
}

parser = OptionParser.new do |opts|
  opts.banner = <<~BANNER
    Capybara RSpec Integration Setup

    Generates configuration files for integrating Capybara with RSpec
    in your Rack-based web application.

    Usage: ruby scripts/setup.rb [options]

  BANNER

  opts.on("--project-dir DIR", "Target project directory (default: current directory)") do |dir|
    options[:project_dir] = File.expand_path(dir)
  end

  opts.on("--driver DRIVER", "Default Capybara driver (default: rack_test)",
          "  Options: rack_test, selenium, selenium_headless,",
          "           selenium_chrome, selenium_chrome_headless") do |driver|
    options[:default_driver] = driver.to_sym
  end

  opts.on("--js-driver DRIVER", "JavaScript driver (default: selenium_chrome_headless)") do |driver|
    options[:javascript_driver] = driver.to_sym
  end

  opts.on("--server SERVER", "Test server (default: puma). Options: puma, webrick") do |server|
    options[:server] = server.to_sym
  end

  opts.on("--wait-time SECONDS", Integer, "Max wait time for async elements (default: 2)") do |time|
    options[:default_max_wait_time] = time
  end

  opts.on("--[no-]rails", "Whether the target is a Rails app (default: true)") do |rails|
    options[:rails_app] = rails
  end

  opts.on("-h", "--help", "Show this help") do
    puts opts
    exit
  end
end

parser.parse!

project_dir = options.delete(:project_dir)

begin
  CapybaraRspecSetup.setup(project_dir: project_dir, **options)
rescue ArgumentError => e
  warn "Configuration error: #{e.message}"
  exit 1
rescue StandardError => e
  warn "Error: #{e.message}"
  warn e.backtrace.first(5).join("\n") if ENV["DEBUG"]
  exit 1
end
