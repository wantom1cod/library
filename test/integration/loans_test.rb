require "test_helper"

class LoansTest < ActionDispatch::IntegrationTest
  test "guest cannot borrow or return" do
    assert_no_difference "Loan.count" do
      post book_loans_path(books(:hobbit))
    end
    assert_redirected_to new_session_path
    patch return_book_loan_path(id: 1)
    assert_redirected_to new_session_path
  end

  test "reader can borrow and return a book with server controlled dates and user" do
    sign_in
    post book_loans_path(books(:hobbit)), params: { user_id: users(:other).id, due_on: "2099-01-01" }
    assert_redirected_to loans_path
    loan = Loan.last
    assert_equal users(:reader), loan.user
    assert_equal Date.current + 14, loan.due_on
    get book_path(books(:hobbit))
    assert_select "a", text: "Перейти к моим книгам"
    get loans_path
    assert_response :success
    assert_select "td", text: /Хоббит/
    patch return_book_loan_path(loan)
    assert_redirected_to loans_path
    assert_equal Date.current, loan.reload.returned_on
    get loans_path
    assert_select ".badge", text: /Возвращена/
  end

  test "cannot see or return someone else's loan" do
    loan = Loan.checkout!(book: books(:hobbit), user: users(:other))
    sign_in
    get loans_path
    assert_select "td", text: /Хоббит/, count: 0
    patch return_book_loan_path(loan)
    assert_response :not_found
    assert_nil loan.reload.returned_on
  end

  test "unavailable book shows a useful message and cannot be borrowed" do
    Loan.checkout!(book: books(:hobbit), user: users(:other))
    sign_in
    get book_path(books(:hobbit))
    assert_select "p", text: /Все экземпляры/
    assert_no_difference "Loan.count" do
      post book_loans_path(books(:hobbit))
    end
    assert_redirected_to book_path(books(:hobbit))
    assert_match "нет свободных экземпляров", flash[:alert]
  end

  test "available book has borrow action and overdue loans are labelled" do
    sign_in
    get book_path(books(:hobbit))
    assert_select "button", text: "Взять на 14 дней"
    Loan.create!(book: books(:orwell), user: users(:reader),
      borrowed_on: Date.current - 20, due_on: Date.current - 6)
    get loans_path
    assert_select ".danger", text: "Просрочена"
  end
end
