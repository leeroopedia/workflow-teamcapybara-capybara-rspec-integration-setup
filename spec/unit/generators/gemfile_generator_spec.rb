# frozen_string_literal: true

require "spec_helper"

RSpec.describe CapybaraRspecSetup::Generators::GemfileGenerator do
  describe "#generate" do
    it "includes capybara gem" do
      gen = described_class.new
      expect(gen.generate).to include("gem 'capybara'")
    end

    it "includes rspec-rails gem" do
      gen = described_class.new
      expect(gen.generate).to include("gem 'rspec-rails'")
    end

    it "includes selenium-webdriver for selenium drivers" do
      gen = described_class.new(javascript_driver: :selenium_chrome_headless)
      expect(gen.generate).to include("gem 'selenium-webdriver'")
    end

    it "omits selenium-webdriver when using rack_test only" do
      gen = described_class.new(javascript_driver: :rack_test)
      expect(gen.generate).not_to include("selenium-webdriver")
    end

    it "wraps gems in a test group" do
      gen = described_class.new
      output = gen.generate
      expect(output).to start_with("group :test do")
      expect(output).to end_with("end")
    end
  end

  describe "#needs_selenium?" do
    it "returns true for selenium drivers" do
      %i[selenium selenium_headless selenium_chrome selenium_chrome_headless].each do |driver|
        gen = described_class.new(javascript_driver: driver)
        expect(gen.needs_selenium?).to be true
      end
    end

    it "returns false for rack_test" do
      gen = described_class.new(javascript_driver: :rack_test)
      expect(gen.needs_selenium?).to be false
    end
  end
end
