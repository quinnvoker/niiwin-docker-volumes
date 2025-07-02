class Ni0000050CreateNsPermissions < ActiveRecord::Migration[6.0]
  def change
    create_table "ns_permissions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.string "ni_workspace_id"
      t.string "ni_resource_id"
      t.jsonb "ni_action_ids"
      t.datetime "starts_at"
      t.datetime "ends_at"
      t.uuid "ns_role_id", null: false
      t.datetime "created_at", precision: 6, null: false
      t.datetime "updated_at", precision: 6, null: false
      t.index ["ns_role_id"], name: "index_ns_permissions_on_ns_role_id"
    end

    add_foreign_key "ns_permissions", "ns_roles"
  end
end
