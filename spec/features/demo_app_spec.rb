# frozen_string_literal: true

require "spec_helper"

# Demonstrates Capybara feature specs against the bundled demo Sinatra app.
# These specs exercise the exact patterns documented in the workflow.

feature "Demo App Homepage" do
  scenario "displays the welcome message" do
    visit "/"

    expect(page).to have_content("Welcome")
    expect(page).to have_css("h1", text: "Welcome")
  end

  scenario "has navigation links" do
    visit "/"

    expect(page).to have_link("Home")
    expect(page).to have_link("About")
    expect(page).to have_link("Login")
  end

  scenario "navigates to the about page" do
    visit "/"

    click_link "About"

    expect(page).to have_current_path("/about")
    expect(page).to have_css("h1", text: "About")
  end
end

feature "Demo App Login" do
  scenario "shows the login form" do
    visit "/login"

    expect(page).to have_field("Email")
    expect(page).to have_field("Password")
    expect(page).to have_button("Sign In")
  end

  scenario "logs in with valid credentials" do
    visit "/login"

    fill_in "Email", with: "user@example.com"
    fill_in "Password", with: "password"
    click_button "Sign In"

    expect(page).to have_current_path("/dashboard")
    expect(page).to have_content("Welcome back")
  end

  scenario "shows error with invalid credentials" do
    visit "/login"

    fill_in "Email", with: "wrong@example.com"
    fill_in "Password", with: "wrong"
    click_button "Sign In"

    expect(page).to have_content("Invalid credentials")
  end
end
