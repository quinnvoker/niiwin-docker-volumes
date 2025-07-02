Rails.application.config.to_prepare do
  Clearance.configure do |config|
    config.allow_sign_up = false
    config.mailer_sender = "reply@example.com"
    config.rotate_csrf_on_sign_in = true
    config.routes = false
    config.user_model = "::NsUser"
    config.sign_in_guards = ["ActiveUserGuard"]
  end
end
