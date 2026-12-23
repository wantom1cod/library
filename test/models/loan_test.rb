require "test_helper"

class LoanTest < ActiveSupport::TestCase
  test "checkout reserves a copy for fourteen days and return releases it" do
    book = books(:hobbit)
    loan = Loan.checkout!(book: book, user: users(:reader))
    assert_equal Date.current, loan.borrowed_on
    assert_equal Date.current + 14, loan.due_on
    assert_equal 0, book.available_copies
    loan.return_book!
    assert_equal Date.current, loan.reload.returned_on
    assert_equal 1, book.available_copies
    loan.return_book!
    assert_equal 1, book.available_copies
    assert Loan.checkout!(book: book, user: users(:reader)).persisted?
  end

  test "last copy cannot be issued again" do
    Loan.checkout!(book: books(:hobbit), user: users(:reader))
    assert_raises(ActiveRecord::RecordInvalid) do
      Loan.checkout!(book: books(:hobbit), user: users(:other))
    end
    assert_equal 1, Loan.count
  end

  test "same reader cannot take two copies of a book" do
    Loan.checkout!(book: books(:orwell), user: users(:reader))
    assert_raises(ActiveRecord::RecordInvalid) do
      Loan.checkout!(book: books(:orwell), user: users(:reader))
    end
  end

  test "dates associations and return range are validated" do
    assert_not Loan.new.valid?
    [
      { borrowed_on: Date.current + 1 }, { due_on: Date.current },
      { returned_on: Date.current - 1 }, { returned_on: Date.current + 1 }
    ].each do |attributes|
      loan = Loan.new(book: books(:hobbit), user: users(:reader),
        borrowed_on: Date.current, due_on: Date.current + 14)
      loan.assign_attributes(attributes)
      assert_not loan.valid?, attributes.inspect
    end
  end

  test "overdue excludes returned books" do
    loan = Loan.create!(book: books(:hobbit), user: users(:reader),
      borrowed_on: Date.current - 20, due_on: Date.current - 6)
    assert loan.overdue?
    assert_includes Loan.overdue, loan
    loan.return_book!
    assert_not loan.overdue?
    assert_empty Loan.overdue
  end

  test "loan identity and completed return cannot be changed" do
    loan = Loan.checkout!(book: books(:hobbit), user: users(:reader))
    assert_not loan.update(user: users(:other))
    loan.reload.return_book!
    assert_not loan.update(returned_on: nil)
  end
  test "reader can borrow the same book after an overdue return" do
    book = books(:hobbit)
    reader = users(:reader)

    old_loan = Loan.create!(
      book: book,
      user: reader,
      borrowed_on: Date.current - 20,
      due_on: Date.current - 6
    )

    assert old_loan.overdue?
    assert_equal 0, book.available_copies

    assert_raises(ActiveRecord::RecordInvalid) do
      Loan.checkout!(book: book, user: reader)
    end

    old_loan.return_book!

    assert_equal Date.current, old_loan.reload.returned_on
    assert_not old_loan.overdue?
    assert_equal 1, book.available_copies

    new_loan = nil

    assert_difference "Loan.count", 1 do
      new_loan = Loan.checkout!(book: book, user: reader)
    end

    assert_not_equal old_loan.id, new_loan.id
    assert_equal Date.current, new_loan.borrowed_on
    assert_equal Date.current + 14, new_loan.due_on
    assert_nil new_loan.returned_on
    assert_not new_loan.overdue?
    assert_equal Date.current, old_loan.reload.returned_on
    assert_equal 0, book.available_copies
  end
end
