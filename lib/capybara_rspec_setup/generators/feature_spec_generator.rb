# frozen_string_literal: true

require "fileutils"

module CapybaraRspecSetup
  module Generators
    # Generates an example feature spec demonstrating Capybara's DSL.
    #
    # Creates a sample spec file that shows the feature/scenario aliases,
    # common Capybara interactions, and proper test structure.
    #
    # @example
    #   gen = FeatureSpecGenerator.new(project_dir: "/my/app")
    #   gen.generate
    #
    class FeatureSpecGenerator
      # @param project_dir [String] root directory of the target project
      # @param spec_name [String] name for the generated spec (default: "homepage")
      def initialize(project_dir:, spec_name: "homepage")
        @project_dir = project_dir
        @spec_name = spec_name
      end

      # Generates a feature spec file in spec/features/.
      #
      # @return [String] path to the generated file
      def generate
        content = build_content
        output_path = File.join(@project_dir, "spec", "features", "#{@spec_name}_spec.rb")

        FileUtils.mkdir_p(File.dirname(output_path))
        File.write(output_path, content)

        puts "Generated: #{output_path}"
        output_path
      end

      # Returns the generated content without writing to disk.
      #
      # @return [String] the file content
      def to_s
        build_content
      end

      private

      def build_content
        <<~'RUBY'
          # frozen_string_literal: true

          require "rails_helper"

          # Feature specs use Capybara's DSL aliases for readable acceptance tests.
          #
          # DSL aliases provided by capybara/rspec:
          #   feature  → RSpec.describe ..., type: :feature
          #   scenario → it
          #   background → before
          #   given / given! → let / let!
          #
          # All Capybara session methods are available directly:
          #   visit, find, fill_in, click_button, have_selector, etc.

          feature "Homepage" do
            background do
              # Setup runs before each scenario (alias for `before`)
            end

            scenario "displays the welcome message" do
              visit root_path

              expect(page).to have_content("Welcome")
              expect(page).to have_css("h1")
            end

            scenario "navigates to the about page" do
              visit root_path

              click_link "About"

              expect(page).to have_current_path("/about")
              expect(page).to have_content("About")
            end

            # Tag with js: true to use the JavaScript driver (e.g., Selenium)
            scenario "handles dynamic content", js: true do
              visit root_path

              click_button "Load More"

              # Capybara auto-waits up to `default_max_wait_time` seconds
              expect(page).to have_selector(".dynamic-item", minimum: 1)
            end
          end
        RUBY
      end
    end
  end
end
