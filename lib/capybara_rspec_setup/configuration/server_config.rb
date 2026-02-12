# frozen_string_literal: true

module CapybaraRspecSetup
  module Configuration
    # Manages Capybara server and global option configuration.
    #
    # Controls the embedded test server (Puma by default), wait times,
    # selector matching strategy, and other global settings.
    #
    # @example
    #   config = ServerConfig.new(
    #     server: :puma,
    #     server_options: { Silent: true },
    #     default_max_wait_time: 5,
    #     match: :smart
    #   )
    #   config.to_ruby
    #
    class ServerConfig
      VALID_SERVERS = %i[default puma webrick].freeze
      VALID_MATCH_STRATEGIES = %i[one first smart prefer_exact].freeze

      attr_reader :server, :server_options, :default_max_wait_time,
                  :match, :raise_server_errors, :default_selector

      # @param server [Symbol] web server to use (default: :puma)
      # @param server_options [Hash] options passed to the server (default: { Silent: true })
      # @param default_max_wait_time [Numeric] seconds to wait for async elements (default: 2)
      # @param match [Symbol] ambiguity resolution strategy (default: :smart)
      # @param raise_server_errors [Boolean] raise server-side errors in tests (default: true)
      # @param default_selector [Symbol] default selector type (default: :css)
      def initialize(
        server: :puma,
        server_options: { Silent: true },
        default_max_wait_time: 2,
        match: :smart,
        raise_server_errors: true,
        default_selector: :css
      )
        @server = server
        @server_options = server_options
        @default_max_wait_time = default_max_wait_time
        @match = match
        @raise_server_errors = raise_server_errors
        @default_selector = default_selector
      end

      # Validates that configuration values are within acceptable ranges.
      #
      # @raise [ArgumentError] if any value is invalid
      # @return [true]
      def validate!
        unless VALID_SERVERS.include?(@server)
          raise ArgumentError,
                "Unknown server: #{@server.inspect}. Valid: #{VALID_SERVERS.inspect}"
        end

        unless VALID_MATCH_STRATEGIES.include?(@match)
          raise ArgumentError,
                "Unknown match strategy: #{@match.inspect}. Valid: #{VALID_MATCH_STRATEGIES.inspect}"
        end

        unless @default_max_wait_time.is_a?(Numeric) && @default_max_wait_time >= 0
          raise ArgumentError,
                "default_max_wait_time must be a non-negative number, got: #{@default_max_wait_time.inspect}"
        end

        true
      end

      # Generates Ruby source code that configures Capybara server and options.
      #
      # @return [String] Ruby code for server/option configuration
      def to_ruby
        lines = []
        lines << "# Server and global options"
        lines << "# Puma is the default server; Silent: true suppresses request logs."
        if @server_options.empty?
          lines << "Capybara.server = #{@server.inspect}"
        else
          lines << "Capybara.server = #{@server.inspect}, #{@server_options.inspect}"
        end
        lines << "Capybara.default_max_wait_time = #{@default_max_wait_time}"
        lines << "Capybara.default_selector = #{@default_selector.inspect}"
        lines << "Capybara.match = #{@match.inspect}"
        lines << "Capybara.raise_server_errors = #{@raise_server_errors}" if @raise_server_errors
        lines.join("\n")
      end
    end
  end
end
