# frozen_string_literal: true

require "spec_helper"

RSpec.describe CapybaraRspecSetup::Configuration::CapybaraConfigurator do
  describe "#validate!" do
    it "validates successfully with default settings" do
      config = described_class.new
      expect(config.validate!).to be true
    end

    it "propagates driver validation errors" do
      config = described_class.new(default_driver: :phantom)
      expect { config.validate! }.to raise_error(ArgumentError)
    end

    it "propagates server validation errors" do
      config = described_class.new(server: :unicorn)
      expect { config.validate! }.to raise_error(ArgumentError)
    end
  end

  describe "#to_ruby" do
    context "for a Rails application" do
      it "includes capybara/rails require" do
        config = described_class.new(rails_app: true)
        expect(config.to_ruby).to include("require 'capybara/rails'")
      end
    end

    context "for a non-Rails Rack application" do
      it "omits capybara/rails require" do
        config = described_class.new(rails_app: false)
        ruby_code = config.to_ruby

        expect(ruby_code).not_to include("capybara/rails")
        expect(ruby_code).to include("require 'capybara/rspec'")
      end
    end

    it "includes both driver and server configuration" do
      config = described_class.new
      ruby_code = config.to_ruby

      expect(ruby_code).to include("default_driver")
      expect(ruby_code).to include("javascript_driver")
      expect(ruby_code).to include("Capybara.server")
      expect(ruby_code).to include("default_max_wait_time")
    end
  end
end
