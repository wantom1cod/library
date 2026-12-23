require "simplecov"
SimpleCov.start "rails" do
  enable_coverage :branch
  skip "/test/"
  minimum_coverage line: 90, branch: 85
end

ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

class ActiveSupport::TestCase
  fixtures :all
end

class ActionDispatch::IntegrationTest
  setup { Rails.cache.clear }

  def sign_in(user = users(:reader))
    post session_path, params: { email: user.email, password: "TestPassword123!" }
    assert_redirected_to root_path
  end
end
