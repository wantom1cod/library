# Idempotent: existing records and passwords are never overwritten.
ApplicationRecord.transaction do
  fiction = Category.find_or_create_by!(name: "Классика") do |category|
    category.description = "Произведения, которые читают и обсуждают многие поколения."
  end
  fantasy = Category.find_or_create_by!(name: "Фантастика") do |category|
    category.description = "Необычные миры, открытия и путешествия за пределы привычного."
  end
  [
    [ "Фёдор Достоевский", "Русский писатель XIX века, исследователь человеческого характера.",
      "Преступление и наказание", "9780140449136", 1866, fiction,
      "Роман о трудном нравственном выборе, ответственности и поиске пути к новой жизни." ],
    [ "Лев Толстой", "Русский писатель, автор великих реалистических романов.",
      "Война и мир", "9780199232765", 1869, fiction,
      "История нескольких семей на фоне больших исторических событий начала XIX века." ],
    [ "Джордж Оруэлл", "Британский писатель и публицист, известный своими антиутопиями.",
      "1984", "9780451524935", 1949, fantasy,
      "Антиутопия о свободе мысли, памяти и человеческом достоинстве." ],
    [ "Дж. Р. Р. Толкин", "Британский писатель и филолог, создатель мира Средиземья.",
      "Хоббит", "9780547928227", 1937, fantasy,
      "Путешествие Бильбо Бэггинса, в котором тихая жизнь сменяется неожиданными приключениями." ]
  ].each do |name, biography, title, isbn, year, category, description|
    author = Author.find_or_create_by!(name: name) { |record| record.biography = biography }
    Book.find_or_create_by!(isbn: isbn) do |book|
      book.assign_attributes(title: title, author: author, category: category,
        published_year: year, copies_count: 3, description: description)
    end
  end

  admin_email = ENV["ADMIN_EMAIL"]
  admin_password = ENV["ADMIN_PASSWORD"]
  if Rails.env.development?
    admin_email ||= "admin@example.com"
    admin_password ||= "LibraryAdmin123!"
    User.find_or_create_by!(email: "reader@example.com") do |user|
      user.assign_attributes(name: "Читатель", password: "LibraryReader123!",
        password_confirmation: "LibraryReader123!")
    end
  end

  if admin_email.present? && admin_password.present?
    admin = User.find_or_initialize_by(email: admin_email.strip.downcase)
    if admin.new_record?
      admin.assign_attributes(name: "Библиотекарь", role: :admin,
        password: admin_password, password_confirmation: admin_password)
      admin.save!
    elsif !admin.admin?
      raise "ADMIN_EMAIL уже занят читателем. Укажите другой адрес."
    end
  elsif Rails.env.production? && !User.admin.exists?
    raise "Для первой загрузки задайте ADMIN_EMAIL и ADMIN_PASSWORD (минимум 10 символов)."
  end
end
