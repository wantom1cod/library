require "test_helper"

class CatalogModelsTest < ActiveSupport::TestCase
  test "authors and categories require content and unique names" do
    [ Author.new, Category.new ].each { |record| assert_not record.valid? }
    author = Author.new(name: authors(:tolkien).name, biography: "Биография")
    category = Category.new(name: categories(:fantasy).name, description: "Описание")
    [ author, category ].each { |record| assert_not record.valid? }
    author.assign_attributes(name: "x" * 121, biography: "x" * 5001)
    category.assign_attributes(name: "x" * 81, description: "x" * 2001)
    [ author, category ].each do |record|
      assert_not record.valid?
      assert_equal 2, record.errors.count
    end
  end

  test "referenced authors and categories cannot be deleted" do
    assert_not authors(:tolkien).destroy
    assert_not categories(:fantasy).destroy
  end

  test "book requires all business fields and associations" do
    book = Book.new(copies_count: nil)
    assert_not book.valid?
    %i[title description isbn author category published_year copies_count].each do |attribute|
      assert book.errors[attribute].any?, attribute.to_s
    end
  end

  test "book validates year copies ISBN and maximum lengths" do
    [
      { title: "x" * 201 }, { description: "x" * 5001 },
      { published_year: 0 }, { published_year: Date.current.year + 1 },
      { published_year: 2.5 }, { copies_count: 0 }, { copies_count: 1001 },
      { copies_count: 1.5 }, { isbn: "123" }, { isbn: "9780547928228" },
      { isbn: books(:orwell).isbn }
    ].each do |attributes|
      book = Book.find(books(:hobbit).id)
      book.assign_attributes(attributes)
      assert_not book.valid?, attributes.inspect
    end
  end

  test "ISBN separators are normalized" do
    book = books(:hobbit)
    book.isbn = "978-0-547-92822-7"
    assert book.valid?
    assert_equal "9780547928227", book.isbn
  end

  test "inventory cannot be reduced below current loans and history prevents deletion" do
    book = books(:orwell)
    Loan.checkout!(book: book, user: users(:reader))
    Loan.checkout!(book: book, user: users(:other))
    assert_equal 1, book.available_copies
    assert_not book.update(copies_count: 1)
    assert_not book.reload.destroy
  end
end
