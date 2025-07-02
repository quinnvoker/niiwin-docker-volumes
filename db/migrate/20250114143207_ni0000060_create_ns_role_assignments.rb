class Ni0000060CreateNsRoleAssignments < ActiveRecord::Migration[6.0]
  def change
    create_table "ns_role_assignments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.uuid "ns_role_id", null: false
      t.uuid "ns_user_id", null: false
      t.datetime "created_at", precision: 6, null: false
      t.datetime "updated_at", precision: 6, null: false
      t.index ["ns_role_id"], name: "index_ns_role_assignments_on_ns_role_id"
      t.index ["ns_user_id"], name: "index_ns_role_assignments_on_ns_user_id"
    end
    add_foreign_key "ns_role_assignments", "ns_roles"
    add_foreign_key "ns_role_assignments", "ns_users"
  end
end
