# frozen_string_literal: true

# Test-level Capybara configuration for this project's own specs.
# This file demonstrates the exact setup that the workflow generates.

require "capybara/rspec"
require_relative "../../lib/capybara_rspec_setup/examples/sinatra_app"

# Point Capybara at the demo Sinatra app
Capybara.app = CapybaraRspecSetup::Examples::SinatraApp

# Use rack_test for speed — no browser process needed
Capybara.default_driver = :rack_test
Capybara.server = :default
