class Ni0000040CreateNiPatches < ActiveRecord::Migration[6.0]
  def change
    create_table "ni_patches", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.string "state"
      t.uuid "ns_user_id"
      t.jsonb "error_messages", default: [], null: false
      t.jsonb "effects", default: {}, null: false
      t.datetime "created_at", precision: 6, null: false
      t.datetime "updated_at", precision: 6, null: false
      t.index ["ns_user_id"], name: "index_ni_patches_on_ns_user_id"
    end
  end
end
