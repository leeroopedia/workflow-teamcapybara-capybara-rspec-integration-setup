# frozen_string_literal: true

module CapybaraRspecSetup
  module Generators
    # Generates Gemfile entries required for Capybara + RSpec integration.
    #
    # Produces the gem declarations that should be added to a project's
    # Gemfile to enable Capybara-based testing with RSpec.
    #
    # @example
    #   gen = GemfileGenerator.new(javascript_driver: :selenium_chrome_headless)
    #   puts gen.generate
    #
    class GemfileGenerator
      # @param javascript_driver [Symbol] the JS driver to use, determines
      #   whether selenium-webdriver gem is needed
      def initialize(javascript_driver: :selenium_chrome_headless)
        @javascript_driver = javascript_driver
      end

      # Generates Gemfile group content for Capybara testing.
      #
      # @return [String] Gemfile snippet with appropriate gems
      def generate
        lines = []
        lines << "group :test do"
        lines << "  gem 'capybara'"
        lines << "  gem 'rspec-rails'" # Provides RSpec integration for Rails
        lines << "  gem 'selenium-webdriver'" if needs_selenium?
        lines << "end"
        lines.join("\n")
      end

      # Checks if the configured JS driver requires Selenium WebDriver.
      #
      # @return [Boolean]
      def needs_selenium?
        %i[selenium selenium_headless selenium_chrome selenium_chrome_headless]
          .include?(@javascript_driver)
      end
    end
  end
end
