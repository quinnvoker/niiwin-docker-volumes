MoneyRails.configure do |config|
  config.default_currency = :cad
  config.locale_backend = :i18n
  config.no_cents_if_whole = false
end
