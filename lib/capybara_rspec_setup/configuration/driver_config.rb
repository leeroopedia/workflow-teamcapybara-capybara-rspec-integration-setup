# frozen_string_literal: true

module CapybaraRspecSetup
  module Configuration
    # Manages driver selection and registration for Capybara.
    #
    # Capybara ships with several pre-registered drivers:
    #   - :rack_test    — fast, in-process, no JavaScript support
    #   - :selenium     — Firefox via Selenium WebDriver
    #   - :selenium_headless — Firefox headless
    #   - :selenium_chrome   — Chrome with Selenium
    #   - :selenium_chrome_headless — Chrome headless (CI-friendly)
    #
    # @example Selecting drivers
    #   config = DriverConfig.new(
    #     default_driver: :rack_test,
    #     javascript_driver: :selenium_chrome_headless
    #   )
    #   config.apply!
    #
    class DriverConfig
      VALID_DRIVERS = %i[
        rack_test
        selenium
        selenium_headless
        selenium_chrome
        selenium_chrome_headless
      ].freeze

      attr_reader :default_driver, :javascript_driver

      # @param default_driver [Symbol] driver for non-JS specs (default: :rack_test)
      # @param javascript_driver [Symbol] driver for JS specs (default: :selenium_chrome_headless)
      def initialize(default_driver: :rack_test, javascript_driver: :selenium_chrome_headless)
        @default_driver = default_driver
        @javascript_driver = javascript_driver
      end

      # Validates that the configured drivers are recognized.
      #
      # @raise [ArgumentError] if an unknown driver name is specified
      # @return [true]
      def validate!
        validate_driver!(:default_driver, @default_driver)
        validate_driver!(:javascript_driver, @javascript_driver)
        true
      end

      # Generates Ruby source code that configures Capybara drivers.
      #
      # @return [String] Ruby code for driver configuration
      def to_ruby
        lines = []
        lines << "# Driver configuration"
        lines << "# :rack_test is fast but has no JavaScript support."
        lines << "# Selenium drivers launch a real browser for JS-enabled specs."
        lines << "Capybara.default_driver = #{@default_driver.inspect}"
        lines << "Capybara.javascript_driver = #{@javascript_driver.inspect}"
        lines.join("\n")
      end

      private

      def validate_driver!(param_name, value)
        return if VALID_DRIVERS.include?(value)

        raise ArgumentError,
              "Unknown #{param_name}: #{value.inspect}. " \
              "Valid options: #{VALID_DRIVERS.map(&:inspect).join(', ')}"
      end
    end
  end
end
