# frozen_string_literal: true

require "spec_helper"

RSpec.describe CapybaraRspecSetup::Configuration::DriverConfig do
  describe "#validate!" do
    it "accepts valid driver names" do
      config = described_class.new(
        default_driver: :rack_test,
        javascript_driver: :selenium_chrome_headless
      )
      expect(config.validate!).to be true
    end

    it "rejects unknown default driver" do
      config = described_class.new(default_driver: :phantom)
      expect { config.validate! }.to raise_error(ArgumentError, /Unknown default_driver/)
    end

    it "rejects unknown javascript driver" do
      config = described_class.new(javascript_driver: :phantom)
      expect { config.validate! }.to raise_error(ArgumentError, /Unknown javascript_driver/)
    end
  end

  describe "#to_ruby" do
    it "generates valid Ruby configuration code" do
      config = described_class.new(
        default_driver: :rack_test,
        javascript_driver: :selenium_chrome
      )
      ruby_code = config.to_ruby

      expect(ruby_code).to include("Capybara.default_driver = :rack_test")
      expect(ruby_code).to include("Capybara.javascript_driver = :selenium_chrome")
    end
  end
end
