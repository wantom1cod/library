require "test_helper"

class AdminTest < ActionDispatch::IntegrationTest
  test "guest is redirected and reader cannot access any admin action" do
    get admin_books_path
    assert_redirected_to new_session_path
    sign_in
    [ admin_root_path, admin_books_path, admin_authors_path, admin_categories_path, admin_loans_path,
      new_admin_book_path, new_admin_author_path, new_admin_category_path,
      edit_admin_book_path(books(:hobbit)), edit_admin_author_path(authors(:tolkien)),
      edit_admin_category_path(categories(:fantasy)) ].each do |path|
      get path
      assert_response :forbidden
    end
    [ admin_books_path, admin_authors_path, admin_categories_path ].each do |path|
      post path
      assert_response :forbidden
    end
    [ admin_book_path(books(:hobbit)), admin_author_path(authors(:tolkien)),
      admin_category_path(categories(:fantasy)) ].each do |path|
      patch path
      assert_response :forbidden
      delete path
      assert_response :forbidden
    end
    patch return_book_admin_loan_path(id: 1)
    assert_response :forbidden
    assert_equal 2, Book.count
  end

  test "admin pages render" do
    sign_in users(:admin)
    [ admin_root_path, admin_books_path, admin_authors_path, admin_categories_path, admin_loans_path,
      new_admin_book_path, new_admin_author_path, new_admin_category_path,
      edit_admin_book_path(books(:hobbit)), edit_admin_author_path(authors(:tolkien)),
      edit_admin_category_path(categories(:fantasy)) ].each do |path|
      get path
      assert_response :success
    end
  end

  test "admin creates edits and deletes a book" do
    sign_in users(:admin)
    attributes = { title: "Новая книга", isbn: "9780140449136", description: "Описание книги",
      author_id: authors(:tolkien).id, category_id: categories(:fantasy).id,
      published_year: 2000, copies_count: 2 }
    assert_difference "Book.count", 1 do
      post admin_books_path, params: { book: attributes }
    end
    assert_redirected_to admin_books_path
    book = Book.find_by!(isbn: attributes[:isbn])
    patch admin_book_path(book), params: { book: { title: "Новое название" } }
    assert_redirected_to admin_books_path
    assert_equal "Новое название", book.reload.title
    assert_difference "Book.count", -1 do
      delete admin_book_path(book)
    end
    assert_redirected_to admin_books_path
  end

  test "invalid book forms render with errors" do
    sign_in users(:admin)
    post admin_books_path, params: { book: { title: "" } }
    assert_response :unprocessable_entity
    patch admin_book_path(books(:hobbit)), params: { book: { isbn: "bad" } }
    assert_response :unprocessable_entity
    assert_select "[role=alert]"
  end

  test "admin cannot delete a book with loan history or reduce issued stock" do
    book = books(:orwell)
    Loan.checkout!(book: book, user: users(:reader))
    Loan.checkout!(book: book, user: users(:other))
    sign_in users(:admin)
    patch admin_book_path(book), params: { book: { copies_count: 1 } }
    assert_response :unprocessable_entity
    assert_equal 3, book.reload.copies_count
    assert_no_difference "Book.count" do
      delete admin_book_path(book)
    end
    assert_redirected_to admin_books_path
    assert flash[:alert].present?
  end

  test "author management and invalid forms" do
    sign_in users(:admin)
    post admin_authors_path, params: { author: { name: "", biography: "" } }
    assert_response :unprocessable_entity
    assert_difference "Author.count", 1 do
      post admin_authors_path, params: { author: { name: "Новый автор", biography: "Биография" } }
    end
    author = Author.find_by!(name: "Новый автор")
    patch admin_author_path(author), params: { author: { name: "" } }
    assert_response :unprocessable_entity
    patch admin_author_path(author), params: { author: { name: "Другое имя" } }
    assert_redirected_to admin_authors_path
    assert_equal "Другое имя", author.reload.name
    assert_difference "Author.count", -1 do
      delete admin_author_path(author)
    end
    delete admin_author_path(authors(:tolkien))
    assert_redirected_to admin_authors_path
    assert flash[:alert].present?
  end

  test "category management and invalid forms" do
    sign_in users(:admin)
    post admin_categories_path, params: { category: { name: "", description: "" } }
    assert_response :unprocessable_entity
    assert_difference "Category.count", 1 do
      post admin_categories_path, params: { category: { name: "Новая категория", description: "Описание" } }
    end
    category = Category.find_by!(name: "Новая категория")
    patch admin_category_path(category), params: { category: { description: "" } }
    assert_response :unprocessable_entity
    patch admin_category_path(category), params: { category: { name: "Новое название" } }
    assert_redirected_to admin_categories_path
    assert_equal "Новое название", category.reload.name
    assert_difference "Category.count", -1 do
      delete admin_category_path(category)
    end
    delete admin_category_path(categories(:fantasy))
    assert_redirected_to admin_categories_path
    assert flash[:alert].present?
  end

  test "admin can view and return another user's book" do
    loan = Loan.checkout!(book: books(:hobbit), user: users(:reader))
    sign_in users(:admin)
    get admin_loans_path
    assert_response :success
    assert_select "td", text: /reader@example.com/
    patch return_book_admin_loan_path(loan)
    assert_redirected_to admin_loans_path
    assert_equal Date.current, loan.reload.returned_on
  end
end
