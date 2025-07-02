class Ni0000070CreateNiPatchItems < ActiveRecord::Migration[6.0]
  def change
    create_table "ni_patch_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.string "state"
      t.string "operation"
      t.string "subject_type"
      t.string "subject_id"
      t.string "parent_type"
      t.string "parent_id"
      t.uuid "ni_patch_id", null: false
      t.jsonb "attrs", default: {}, null: false
      t.datetime "created_at", precision: 6, null: false
      t.datetime "updated_at", precision: 6, null: false
      t.index ["ni_patch_id"], name: "index_ni_patch_items_on_ni_patch_id"
    end

    add_foreign_key "ni_patch_items", "ni_patches"
  end
end
