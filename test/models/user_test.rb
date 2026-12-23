require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "registration normalizes email and defaults to reader" do
    user = User.create!(name: " Новый ", email: " NEW@Example.com ",
      password: "LongPassword123!", password_confirmation: "LongPassword123!")
    assert_equal "new@example.com", user.email
    assert_equal "Новый", user.name
    assert user.user?
    assert user.authenticate("LongPassword123!")
    assert_not user.authenticate("incorrect")
  end

  test "required fields role lengths and password confirmation are validated" do
    assert_not User.new.valid?
    user = users(:reader)
    [
      { name: "" }, { name: "x" * 81 }, { email: "invalid" },
      { email: "x" * 250 + "@example.com" }, { role: "owner" },
      { password: "short", password_confirmation: "short" },
      { password: "LongPassword123!", password_confirmation: "different" },
      { password: "LongPassword123!", password_confirmation: "" }
    ].each do |attributes|
      candidate = User.find(user.id)
      candidate.assign_attributes(attributes)
      assert_not candidate.valid?, attributes.inspect
    end
  end

  test "email must be unique after normalization" do
    user = users(:other)
    user.email = " READER@EXAMPLE.COM "
    assert_not user.valid?
    assert user.errors[:email].any?
  end

  test "profile update does not require a new password" do
    assert users(:reader).update(name: "Новое имя")
  end

  test "cannot delete a reader with loan history" do
    Loan.checkout!(book: books(:hobbit), user: users(:reader))
    assert_not users(:reader).destroy
  end
end
