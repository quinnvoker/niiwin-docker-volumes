class Ni0000020CreateNsRoles < ActiveRecord::Migration[6.0]
  def change
    create_table "ns_roles", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.string "name"
      t.string "ni_workspace_id"
      t.datetime "created_at", precision: 6, null: false
      t.datetime "updated_at", precision: 6, null: false
    end
  end
end
