# frozen_string_literal: true

require "sinatra/base"

module CapybaraRspecSetup
  module Examples
    # A minimal Sinatra application used for demonstrating and testing
    # the Capybara RSpec integration setup.
    #
    # This app provides simple HTML pages that exercise common Capybara
    # interactions: navigation, form filling, and dynamic content.
    #
    # @example Running standalone
    #   ruby lib/capybara_rspec_setup/examples/sinatra_app.rb
    #
    class SinatraApp < Sinatra::Base
      set :views, File.expand_path("views", __dir__)

      get "/" do
        erb :index
      end

      get "/about" do
        erb :about
      end

      get "/login" do
        erb :login
      end

      post "/login" do
        if params[:email] == "user@example.com" && params[:password] == "password"
          redirect "/dashboard"
        else
          @error = "Invalid credentials"
          erb :login
        end
      end

      get "/dashboard" do
        erb :dashboard
      end
    end
  end
end

if __FILE__ == $PROGRAM_NAME
  CapybaraRspecSetup::Examples::SinatraApp.run!
end
