require "test_helper"

class CsrfTest < ActionDispatch::IntegrationTest
  test "state changes require a valid CSRF token" do
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    post session_path, params: { email: users(:reader).email, password: "TestPassword123!" }
    assert_response :unprocessable_entity

    get new_session_path
    token = Nokogiri::HTML(response.body).at_css("meta[name=csrf-token]")["content"]
    post session_path, params: { email: users(:reader).email, password: "TestPassword123!",
      authenticity_token: token }
    assert_redirected_to root_path
  ensure
    ActionController::Base.allow_forgery_protection = original
  end
end
