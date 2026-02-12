# frozen_string_literal: true

require "spec_helper"

RSpec.describe CapybaraRspecSetup::Configuration::ServerConfig do
  describe "#validate!" do
    it "accepts valid server settings" do
      config = described_class.new
      expect(config.validate!).to be true
    end

    it "rejects unknown server" do
      config = described_class.new(server: :unicorn)
      expect { config.validate! }.to raise_error(ArgumentError, /Unknown server/)
    end

    it "rejects unknown match strategy" do
      config = described_class.new(match: :fuzzy)
      expect { config.validate! }.to raise_error(ArgumentError, /Unknown match strategy/)
    end

    it "rejects negative wait time" do
      config = described_class.new(default_max_wait_time: -1)
      expect { config.validate! }.to raise_error(ArgumentError, /non-negative/)
    end
  end

  describe "#to_ruby" do
    it "generates server configuration code" do
      config = described_class.new(
        server: :puma,
        server_options: { Silent: true },
        default_max_wait_time: 5
      )
      ruby_code = config.to_ruby

      expect(ruby_code).to include("Capybara.server = :puma")
      expect(ruby_code).to include("Silent: true")
      expect(ruby_code).to include("default_max_wait_time = 5")
    end
  end
end
