# frozen_string_literal: true

require_relative "driver_config"
require_relative "server_config"

module CapybaraRspecSetup
  module Configuration
    # Unified Capybara configuration that combines driver and server settings.
    #
    # Acts as the single source of truth for all Capybara configuration options
    # used during the RSpec integration setup workflow.
    #
    # @example
    #   config = CapybaraConfigurator.new(
    #     default_driver: :rack_test,
    #     javascript_driver: :selenium_chrome_headless,
    #     server: :puma,
    #     default_max_wait_time: 5
    #   )
    #   config.validate!
    #   puts config.to_ruby
    #
    class CapybaraConfigurator
      attr_reader :driver_config, :server_config, :rails_app

      # @param default_driver [Symbol] driver for non-JS specs
      # @param javascript_driver [Symbol] driver for JS specs
      # @param server [Symbol] web server to boot
      # @param server_options [Hash] options for the server
      # @param default_max_wait_time [Numeric] async wait time in seconds
      # @param match [Symbol] ambiguity resolution strategy
      # @param raise_server_errors [Boolean] propagate server errors
      # @param default_selector [Symbol] default selector type
      # @param rails_app [Boolean] whether the target is a Rails application
      def initialize(
        default_driver: :rack_test,
        javascript_driver: :selenium_chrome_headless,
        server: :puma,
        server_options: { Silent: true },
        default_max_wait_time: 2,
        match: :smart,
        raise_server_errors: true,
        default_selector: :css,
        rails_app: true
      )
        @driver_config = DriverConfig.new(
          default_driver: default_driver,
          javascript_driver: javascript_driver
        )
        @server_config = ServerConfig.new(
          server: server,
          server_options: server_options,
          default_max_wait_time: default_max_wait_time,
          match: match,
          raise_server_errors: raise_server_errors,
          default_selector: default_selector
        )
        @rails_app = rails_app
      end

      # Delegates to the driver config for convenience.
      def default_driver
        @driver_config.default_driver
      end

      # Delegates to the driver config for convenience.
      def javascript_driver
        @driver_config.javascript_driver
      end

      # Validates all configuration sections.
      #
      # @raise [ArgumentError] if any configuration is invalid
      # @return [true]
      def validate!
        @driver_config.validate!
        @server_config.validate!
        true
      end

      # Generates the complete Capybara configuration as Ruby source.
      #
      # @return [String] Ruby code for the full configuration
      def to_ruby
        sections = []
        sections << require_section
        sections << ""
        sections << @driver_config.to_ruby
        sections << ""
        sections << @server_config.to_ruby
        sections.join("\n")
      end

      private

      def require_section
        lines = []
        lines << "# Capybara integration requires"
        if @rails_app
          lines << "require 'capybara/rails'"
          lines << "require 'capybara/rspec'"
        else
          lines << "require 'capybara/rspec'"
        end
        lines.join("\n")
      end
    end
  end
end
