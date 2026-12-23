class CreateLibrary < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false, limit: 80
      t.string :email, null: false, limit: 254
      t.string :password_digest, null: false
      t.integer :role, null: false, default: 0
      t.timestamps
    end
    add_index :users, :email, unique: true
    add_check_constraint :users, "role IN (0, 1)", name: "users_valid_role"

    create_table :authors do |t|
      t.string :name, null: false, limit: 120
      t.text :biography, null: false
      t.timestamps
    end
    add_index :authors, :name, unique: true

    create_table :categories do |t|
      t.string :name, null: false, limit: 80
      t.text :description, null: false
      t.timestamps
    end
    add_index :categories, :name, unique: true

    create_table :books do |t|
      t.references :author, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.string :title, null: false, limit: 200
      t.string :isbn, null: false, limit: 13
      t.text :description, null: false
      t.integer :published_year, null: false
      t.integer :copies_count, null: false, default: 1
      t.timestamps
    end
    add_index :books, :isbn, unique: true
    add_check_constraint :books, "copies_count BETWEEN 1 AND 1000", name: "books_valid_copies"
    add_check_constraint :books, "published_year > 0", name: "books_valid_year"

    create_table :loans do |t|
      t.references :book, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.date :borrowed_on, null: false
      t.date :due_on, null: false
      t.date :returned_on
      t.timestamps
    end
    add_index :loans, [ :user_id, :book_id ], unique: true,
      where: "returned_on IS NULL", name: "one_active_loan_per_user_and_book"
    add_check_constraint :loans, "due_on > borrowed_on", name: "loans_valid_due_date"
    add_check_constraint :loans, "returned_on IS NULL OR returned_on >= borrowed_on",
      name: "loans_valid_return_date"
  end
end
