require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  test "guest can view registration and sign in forms" do
    get new_registration_path
    assert_response :success
    assert_select "input[name='user[password]']"
    get new_session_path
    assert_response :success
  end

  test "registration ignores attempted role elevation" do
    assert_difference "User.count", 1 do
      post registration_path, params: { user: { name: "Новый", email: "new@example.com",
        password: "LongPassword123!", password_confirmation: "LongPassword123!", role: "admin" } }
    end
    assert_redirected_to root_path
    assert User.find_by!(email: "new@example.com").user?
    get admin_books_path
    assert_response :forbidden
  end

  test "invalid registration renders errors" do
    assert_no_difference "User.count" do
      post registration_path, params: { user: { name: "", email: "bad", password: "123" } }
    end
    assert_response :unprocessable_entity
    assert_select "[role=alert]"
  end

  test "login accepts normalized email and logout removes access" do
    post session_path, params: { email: " READER@EXAMPLE.COM ", password: "TestPassword123!" }
    assert_redirected_to root_path
    get loans_path
    assert_response :success
    delete session_path
    assert_redirected_to root_path
    get loans_path
    assert_redirected_to new_session_path
  end

  test "incorrect credentials do not authenticate" do
    post session_path, params: { email: users(:reader).email, password: "wrong" }
    assert_response :unprocessable_entity
    get loans_path
    assert_redirected_to new_session_path
  end

  test "sign in attempts are rate limited" do
    11.times { post session_path, params: { email: "unknown@example.com", password: "wrong" } }
    assert_redirected_to new_session_path
    assert_match "Слишком много попыток", flash[:alert]
  end
end
