#!/usr/bin/env ruby
# frozen_string_literal: true

# Verifies that Capybara RSpec integration is properly configured.
#
# Checks for the presence of required gems, configuration files,
# and validates the setup against common mistakes.
#
# Usage:
#   ruby scripts/verify_setup.rb --project-dir /path/to/app
#   ruby scripts/verify_setup.rb --help

require "optparse"

$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))
require "capybara_rspec_setup"

options = {
  project_dir: Dir.pwd
}

OptionParser.new do |opts|
  opts.banner = <<~BANNER
    Verify Capybara RSpec Setup

    Checks that the Capybara integration is properly configured
    in the target project.

    Usage: ruby scripts/verify_setup.rb [options]

  BANNER

  opts.on("--project-dir DIR", "Target project directory (default: current directory)") do |dir|
    options[:project_dir] = File.expand_path(dir)
  end

  opts.on("-h", "--help", "Show this help") do
    puts opts
    exit
  end
end.parse!

project_dir = options[:project_dir]
checks_passed = 0
checks_failed = 0

def check(description, &block)
  result = block.call
  if result
    puts "  [PASS] #{description}"
    true
  else
    puts "  [FAIL] #{description}"
    false
  end
rescue StandardError => e
  puts "  [FAIL] #{description} (#{e.message})"
  false
end

puts "== Verifying Capybara RSpec Setup =="
puts "Project: #{project_dir}"
puts

# Step 1: Check Gemfile
puts "Step 1: Gem Dependencies"
gemfile_path = File.join(project_dir, "Gemfile")

result = check("Gemfile exists") { File.exist?(gemfile_path) }
if result
  checks_passed += 1
  gemfile_content = File.read(gemfile_path)

  if check("capybara gem declared") { gemfile_content.include?("capybara") }
    checks_passed += 1
  else
    checks_failed += 1
  end

  if check("rspec gem declared") { gemfile_content.match?(/rspec/) }
    checks_passed += 1
  else
    checks_failed += 1
  end
else
  checks_failed += 1
  puts "    Skipping Gemfile content checks."
end

puts

# Step 2: Check spec support files
puts "Step 2: Configuration Files"
support_file = File.join(project_dir, "spec", "support", "capybara.rb")

if check("spec/support/capybara.rb exists") { File.exist?(support_file) }
  checks_passed += 1
  support_content = File.read(support_file)

  if check("capybara/rspec required") { support_content.include?("capybara/rspec") }
    checks_passed += 1
  else
    checks_failed += 1
  end

  if check("driver configured") { support_content.match?(/default_driver|javascript_driver/) }
    checks_passed += 1
  else
    checks_failed += 1
  end
else
  checks_failed += 1
end

puts

# Step 3: Check spec directory structure
puts "Step 3: Directory Structure"

if check("spec/ directory exists") { Dir.exist?(File.join(project_dir, "spec")) }
  checks_passed += 1
else
  checks_failed += 1
end

features_dir = File.join(project_dir, "spec", "features")
system_dir = File.join(project_dir, "spec", "system")

if check("spec/features/ or spec/system/ exists") { Dir.exist?(features_dir) || Dir.exist?(system_dir) }
  checks_passed += 1
else
  checks_failed += 1
end

puts
puts "== Results =="
total = checks_passed + checks_failed
puts "#{checks_passed}/#{total} checks passed"

if checks_failed.zero?
  puts "Setup verified successfully!"
  exit 0
else
  puts "#{checks_failed} check(s) failed. Review the output above."
  exit 1
end
