class Ni0000030CreateNsUsers < ActiveRecord::Migration[6.0]
  def change
    create_table "ns_users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.string "email"
      t.string "first_name"
      t.string "last_name"
      t.datetime "created_at", precision: 6, null: false
      t.datetime "updated_at", precision: 6, null: false
      t.string "encrypted_password", limit: 128
      t.string "confirmation_token", limit: 128
      t.string "remember_token", limit: 128
      t.index ["email"], name: "index_ns_users_on_email"
      t.index ["remember_token"], name: "index_ns_users_on_remember_token"
    end
  end
end
