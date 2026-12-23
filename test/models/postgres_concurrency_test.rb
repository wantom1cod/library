require "test_helper"

# SQLite has no SELECT FOR UPDATE; test the production database's locking separately.
if ActiveRecord::Base.connection.adapter_name == "PostgreSQL"
  class PostgresConcurrencyTest < ActiveSupport::TestCase
    self.use_transactional_tests = false

    test "two concurrent readers cannot borrow the same last copy" do
      book = books(:hobbit)
      ready = Queue.new
      start = Queue.new
      results = [ users(:reader).id, users(:other).id ].map do |user_id|
        Thread.new do
          ActiveRecord::Base.connection_pool.with_connection do
            reader = User.find(user_id)
            copy = Book.find(book.id)
            ready << true
            start.pop
            begin
              Loan.checkout!(book: copy, user: reader)
              :issued
            rescue ActiveRecord::RecordInvalid
              :unavailable
            end
          end
        end
      end
      2.times { ready.pop }
      2.times { start << true }
      assert_equal [ :issued, :unavailable ], results.map(&:value).sort
      assert_equal 1, book.loans.active.count
      assert_equal 0, book.available_copies
    ensure
      results&.each(&:join)
      Loan.where(book_id: book.id).delete_all if book
    end
  end
end
