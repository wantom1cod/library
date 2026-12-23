Rails.application.config.session_store :cookie_store,
  key: "_library_session", expire_after: 12.hours, same_site: :lax,
  secure: Rails.env.production?
