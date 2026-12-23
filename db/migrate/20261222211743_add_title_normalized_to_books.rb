
class AddTitleNormalizedToBooks < ActiveRecord::Migration[8.1]
  class MigrationBook < ActiveRecord::Base
    self.table_name = "books"
  end

  def up
    add_column :books, :title_normalized, :string

    MigrationBook.reset_column_information
    MigrationBook.find_each do |book|
      book.update_columns(title_normalized: book.title.downcase)
    end

    change_column_null :books, :title_normalized, false
  end

  def down
    remove_column :books, :title_normalized
  end
end
