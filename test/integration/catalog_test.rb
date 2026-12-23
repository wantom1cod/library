require "test_helper"

class CatalogIntegrationTest < ActionDispatch::IntegrationTest
  test "guest can browse books and see sign in link" do
    get root_path
    assert_response :success
    assert_select ".book-card", count: 2
    get book_path(books(:hobbit))
    assert_response :success
    assert_select "a[href=?]", new_session_path, text: "Войти, чтобы взять книгу"
  end

  test "search and category filters work together" do
    get books_path, params: { q: "1984", category_id: categories(:fiction).id }
    assert_select ".book-card", count: 1
    assert_select "h3", text: "1984"
    get books_path, params: { q: "1984", category_id: categories(:fantasy).id }
    assert_select ".book-card", count: 0
  end

  test "wildcards are literal and empty pages are rendered" do
    get books_path, params: { q: "%" }
    assert_select ".book-card", count: 0
    get books_path, params: { page: -1 }
    assert_response :success
    assert_select ".book-card", count: 2
    get books_path, params: { page: 2 }
    assert_select ".book-card", count: 0
    assert_select "nav.pagination a", text: "← Назад"
  end

  test "missing book returns not found" do
    get book_path(id: 0)
    assert_response :not_found
  end

  test "book descriptions are escaped" do
    books(:hobbit).update!(description: '<script>alert("x")</script>')
    get book_path(books(:hobbit))
    assert_select "article script", count: 0
  end

  test "search is case insensitive for Cyrillic titles" do
    [ "хоббит", "Хоббит", "ХОББИТ", "хОбБиТ", "хоб", "  хоббит  " ].each do |query|
      get books_path, params: { q: query }
      assert_response :success
      assert_select ".book-card", count: 1
      assert_select "h3", text: "Хоббит"
    end
  end

  test "normalized title is updated when book title changes" do
    book = books(:hobbit)
    book.update!(title: "Война и мир")

    assert_equal "Война и мир", book.reload.title
    assert_equal "война и мир", book.title_normalized
  end

  test "normalized title is generated for new books" do
    book = books(:hobbit).dup
    book.title = "НОВАЯ КНИГА"
    book.isbn = "9780306406157"
    book.save!

    assert_equal "новая книга", book.reload.title_normalized
  end
end
