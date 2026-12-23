# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_22_211743) do
  create_table "authors", force: :cascade do |t|
    t.string "name", limit: 120, null: false
    t.text "biography", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_authors_on_name", unique: true
  end

  create_table "books", force: :cascade do |t|
    t.integer "author_id", null: false
    t.integer "category_id", null: false
    t.string "title", limit: 200, null: false
    t.string "isbn", limit: 13, null: false
    t.text "description", null: false
    t.integer "published_year", null: false
    t.integer "copies_count", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "title_normalized", null: false
    t.index ["author_id"], name: "index_books_on_author_id"
    t.index ["category_id"], name: "index_books_on_category_id"
    t.index ["isbn"], name: "index_books_on_isbn", unique: true
    t.check_constraint "copies_count BETWEEN 1 AND 1000", name: "books_valid_copies"
    t.check_constraint "published_year > 0", name: "books_valid_year"
  end

  create_table "categories", force: :cascade do |t|
    t.string "name", limit: 80, null: false
    t.text "description", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_categories_on_name", unique: true
  end

  create_table "loans", force: :cascade do |t|
    t.integer "book_id", null: false
    t.integer "user_id", null: false
    t.date "borrowed_on", null: false
    t.date "due_on", null: false
    t.date "returned_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["book_id"], name: "index_loans_on_book_id"
    t.index ["user_id", "book_id"], name: "one_active_loan_per_user_and_book", unique: true, where: "returned_on IS NULL"
    t.index ["user_id"], name: "index_loans_on_user_id"
    t.check_constraint "due_on > borrowed_on", name: "loans_valid_due_date"
    t.check_constraint "returned_on IS NULL OR returned_on >= borrowed_on", name: "loans_valid_return_date"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", limit: 80, null: false
    t.string "email", limit: 254, null: false
    t.string "password_digest", null: false
    t.integer "role", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.check_constraint "role IN (0, 1)", name: "users_valid_role"
  end

  add_foreign_key "books", "authors"
  add_foreign_key "books", "categories"
  add_foreign_key "loans", "books"
  add_foreign_key "loans", "users"
end
