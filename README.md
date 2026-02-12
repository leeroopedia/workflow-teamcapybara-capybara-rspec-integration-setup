# Capybara RSpec Integration Setup

> Automate the setup of Capybara with RSpec for feature and system testing of Rack-based web applications.

## Overview

### What is this?

This project provides a structured workflow and tooling for integrating [Capybara](https://github.com/teamcapybara/capybara) with [RSpec](https://rspec.info/) in Ruby web applications. It handles everything from gem dependencies and driver selection to writing your first feature spec and verifying proper session cleanup between tests.

### Why use this?

Setting up Capybara with RSpec correctly involves several interconnected configuration decisions: choosing drivers, configuring the test server, understanding the DSL aliases, and ensuring sessions reset properly between tests. Getting any of these wrong leads to flaky tests, cross-test pollution, or confusing failures. This workflow codifies the setup process so you get it right the first time.

### When to use this?

Use this workflow when you have a Rack-based web application (Rails, Sinatra, or any Rack app) and need to add integration or acceptance tests with RSpec. This is the foundational setup that must be completed before writing any Capybara-based specs.

**Example use cases:**
- Setting up feature tests for a new Rails application
- Adding integration tests to an existing Sinatra API
- Migrating from another test framework to RSpec + Capybara
- Standardizing Capybara configuration across a team

---

## Quick Start

### Prerequisites

- Ruby 3.0+
- Bundler 2.x
- A Rack-based web application (Rails, Sinatra, etc.)

### Installation

```bash
git clone https://github.com/leeroopedia/workflow-teamcapybara-capybara-rspec-integration-setup.git
cd workflow-teamcapybara-capybara-rspec-integration-setup
bundle install
```

### Basic Usage

Generate Capybara configuration for your project:

```bash
ruby scripts/setup.rb --project-dir /path/to/your/app
```

Or run the bundled demo specs to see the workflow in action:

```bash
bundle exec rspec spec/features/
```

---

## Project Structure

```
workflow-teamcapybara-capybara-rspec-integration-setup/
├── README.md
├── Gemfile
├── .rspec
├── .gitignore
├── config/
│   ├── default.yml              # Default configuration values
│   └── ci.yml                   # CI-optimized configuration
├── lib/
│   ├── capybara_rspec_setup.rb  # Main entry point
│   └── capybara_rspec_setup/
│       ├── version.rb
│       ├── configuration/
│       │   ├── driver_config.rb          # Driver selection and validation
│       │   ├── server_config.rb          # Server and global options
│       │   └── capybara_configurator.rb  # Unified configuration
│       ├── generators/
│       │   ├── gemfile_generator.rb      # Generates Gemfile entries
│       │   ├── spec_helper_generator.rb  # Generates spec/support/capybara.rb
│       │   └── feature_spec_generator.rb # Generates example feature specs
│       └── examples/
│           ├── sinatra_app.rb            # Demo Rack app for testing
│           └── views/                    # ERB templates for demo app
├── scripts/
│   ├── setup.rb                 # Main setup entry point
│   ├── generate_example_spec.rb # Generate sample feature specs
│   └── verify_setup.rb          # Verify configuration is correct
└── spec/
    ├── spec_helper.rb
    ├── support/
    │   └── capybara_setup.rb    # Capybara config for this project's specs
    ├── features/
    │   └── demo_app_spec.rb     # Feature specs against the demo app
    └── unit/
        └── configuration/       # Unit tests for configuration classes
```

**Why this structure?** This is a Ruby library/tooling project, so it follows standard Ruby gem conventions: `lib/` for source code organized by module, `spec/` for tests (split into feature and unit), `scripts/` for CLI entry points, and `config/` for YAML configuration presets. The `examples/` directory contains a working demo app that makes the specs self-contained and runnable.

---

## Configuration

### Key Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `default_driver` | Driver for non-JS specs | `:rack_test` |
| `javascript_driver` | Driver for `js: true` specs | `:selenium_chrome_headless` |
| `server` | Embedded web server | `:puma` |
| `default_max_wait_time` | Seconds to wait for async elements | `2` |
| `match` | Ambiguity resolution strategy | `:smart` |
| `raise_server_errors` | Propagate server errors to tests | `true` |
| `default_selector` | Default selector type | `:css` |
| `rails_app` | Whether the target is a Rails app | `true` |

### Available Drivers

| Driver | Browser | JavaScript | Speed | Use Case |
|--------|---------|------------|-------|----------|
| `:rack_test` | None (in-process) | No | Fastest | Most specs |
| `:selenium` | Firefox | Yes | Slow | Firefox-specific testing |
| `:selenium_headless` | Firefox (headless) | Yes | Medium | CI with Firefox |
| `:selenium_chrome` | Chrome | Yes | Slow | Chrome-specific testing |
| `:selenium_chrome_headless` | Chrome (headless) | Yes | Medium | CI default for JS specs |

---

## Detailed Usage

### Step-by-Step Workflow

The workflow follows 6 steps, matching [Capybara's integration pattern](https://github.com/teamcapybara/capybara#using-capybara-with-rspec):

#### Step 1: Add Gem Dependencies

Add to your Gemfile:

```ruby
group :test do
  gem 'capybara'
  gem 'selenium-webdriver'  # Only if using Selenium drivers
  gem 'rspec-rails'
end
```

#### Step 2: Require the Integration Module

In your `spec/rails_helper.rb` (Rails) or `spec/spec_helper.rb` (non-Rails):

```ruby
# Rails applications
require 'capybara/rails'   # Auto-sets Capybara.app = Rails.application
require 'capybara/rspec'   # Includes DSL and matchers for feature/system specs

# Non-Rails Rack applications
require 'capybara/rspec'
Capybara.app = MyRackApp   # Set your Rack app manually
```

#### Step 3: Configure Drivers

```ruby
Capybara.default_driver = :rack_test                # Fast, no JS
Capybara.javascript_driver = :selenium_chrome_headless  # For js: true specs
```

#### Step 4: Configure Server and Options

```ruby
Capybara.server = :puma, { Silent: true }
Capybara.default_max_wait_time = 2
Capybara.default_selector = :css
Capybara.match = :smart
```

#### Step 5: Write Feature Specs

```ruby
# spec/features/login_spec.rb
feature "User Login" do
  background do
    # Runs before each scenario (alias for `before`)
  end

  scenario "with valid credentials" do
    visit "/login"

    fill_in "Email", with: "user@example.com"
    fill_in "Password", with: "secret"
    click_button "Sign In"

    expect(page).to have_current_path("/dashboard")
    expect(page).to have_content("Welcome back")
  end

  scenario "with JavaScript interactions", js: true do
    visit "/login"

    # This spec uses the JavaScript driver (Selenium)
    fill_in "Email", with: "user@example.com"
    expect(page).to have_css(".email-validated")  # Auto-waits
  end
end
```

**DSL aliases provided by `capybara/rspec`:**

| Capybara Alias | RSpec Equivalent |
|----------------|-----------------|
| `feature` | `describe ..., type: :feature` |
| `scenario` | `it` |
| `background` | `before` |
| `given` / `given!` | `let` / `let!` |

#### Step 6: Session Cleanup (Automatic)

When `capybara/rspec` is loaded, after-hooks are automatically registered:

```ruby
# This happens automatically — no manual setup required
config.after do
  if self.class.include?(Capybara::DSL)
    Capybara.reset_sessions!    # Clears cookies, resets page
    Capybara.use_default_driver # Reverts to default driver
  end
end
```

### Advanced Options

```bash
# Generate config for a non-Rails Rack app with custom wait time
ruby scripts/setup.rb \
  --project-dir /path/to/app \
  --no-rails \
  --driver rack_test \
  --js-driver selenium_chrome_headless \
  --wait-time 5

# Generate an example feature spec
ruby scripts/generate_example_spec.rb \
  --project-dir /path/to/app \
  --name login

# Verify your setup is correct
ruby scripts/verify_setup.rb --project-dir /path/to/app
```

---

## Development

### Running Tests

```bash
# Run all specs
bundle exec rspec

# Run only feature specs (against the demo Sinatra app)
bundle exec rspec spec/features/

# Run only unit tests
bundle exec rspec spec/unit/
```

---

## References

- [Capybara GitHub Repository](https://github.com/teamcapybara/capybara)
- [Capybara README — Using with RSpec](https://github.com/teamcapybara/capybara#using-capybara-with-rspec)
- [RSpec Documentation](https://rspec.info/features/6-0/rspec-rails/)
- Key source files in Capybara:
  - `lib/capybara/rspec.rb` — RSpec hooks (DSL inclusion, session cleanup)
  - `lib/capybara/rspec/features.rb` — Feature DSL aliases
  - `lib/capybara/dsl.rb` — DSL module with `page` method
  - `lib/capybara/config.rb` — Global configuration
  - `lib/capybara/session/config.rb` — Per-session configuration
  - `lib/capybara/registrations/drivers.rb` — Pre-registered drivers

---

## License

This project is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
