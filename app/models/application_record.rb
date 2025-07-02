class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true
  # Sort records by date of creation instead of primary key
  self.implicit_order_column = :created_at

  # Use errors_any? instead of `!instance.valid?` in the context of interactions.
  delegate :any?, to: :errors, prefix: true
  # Use errors_empty? instead of `instance.valid?` in the context of interactions.
  delegate :empty?, to: :errors, prefix: true
end
