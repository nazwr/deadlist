require 'open3'
require 'rbconfig'

# Absolute, because other scenarios change the working directory
LIB_DIR = File.expand_path('../../lib', __dir__)

When('deadlist is required in a fresh Ruby process') do
  script = 'require "deadlist"; puts $LOADED_FEATURES.grep(%r{/pry\.rb\z})'
  @loaded_pry, @load_errors, @load_status = Open3.capture3(RbConfig.ruby, "-I#{LIB_DIR}", '-e', script)
end

Then('pry should not be loaded') do
  expect(@load_status).to be_success, @load_errors
  expect(@loaded_pry).to be_empty
end
