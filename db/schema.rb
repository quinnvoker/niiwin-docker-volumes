# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2025_01_14_143224) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pgcrypto"
  enable_extension "plpgsql"

  create_table "active_storage_attachments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.uuid "record_id", null: false
    t.uuid "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "ni_data_exports", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "state", null: false
    t.datetime "started_at", null: false
    t.datetime "ended_at"
    t.string "path_to_archive"
    t.string "recent_schema_versions"
    t.uuid "started_by_ns_user_id", null: false
    t.bigint "total_archive_size_in_bytes"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["started_by_ns_user_id"], name: "ix_ni_data_exports_on_started_by_ns_user_id"
    t.index ["state"], name: "ix_ni_data_exports_on_state", unique: true, where: "((state)::text = 'in_progress'::text)"
  end

  create_table "ni_patch_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "state"
    t.string "subject_operation"
    t.string "subject_type"
    t.string "subject_id"
    t.string "parent_type"
    t.string "parent_id"
    t.uuid "ni_patch_id", null: false
    t.jsonb "subject_attrs", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "related_ops", default: [], null: false
    t.index ["ni_patch_id"], name: "index_ni_patch_items_on_ni_patch_id"
  end

  create_table "ni_patches", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "state"
    t.uuid "ns_user_id"
    t.jsonb "error_messages", default: [], null: false
    t.jsonb "effects", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "context"
    t.index ["ns_user_id"], name: "index_ni_patches_on_ns_user_id"
  end

  create_table "ni_spreadsheet_data_imports", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "ns_user_id", null: false
    t.string "state"
    t.jsonb "data", default: []
    t.jsonb "mappings", default: []
    t.boolean "first_row_is_col_names"
    t.jsonb "statistics", default: {}
    t.jsonb "lookup_settings", default: {}
    t.string "file_name"
    t.index ["ns_user_id"], name: "index_ni_data_imports_on_ns_user_id"
  end

  create_table "ns_cms_site_resources", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "title"
    t.string "description"
    t.string "type"
    t.string "resource_id"
    t.uuid "ns_cms_site_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ns_cms_site_id"], name: "index_ns_cms_site_resources_on_ns_cms_site_id"
  end

  create_table "ns_cms_sites", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name"
    t.string "page_body_format"
    t.string "legacy_url"
    t.string "legacy_site_url"
    t.string "time_zone"
    t.jsonb "data", default: {}, null: false
    t.jsonb "theme_data_fields", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "ns_page_block_resources", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "title"
    t.string "description"
    t.string "type"
    t.string "resource_id"
    t.uuid "ns_page_block_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ns_page_block_id"], name: "index_ns_page_block_resources_on_ns_page_block_id"
  end

  create_table "ns_page_blocks", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name"
    t.string "slug"
    t.uuid "ns_page_id"
    t.string "ni_page_block_type_class"
    t.string "legacy_ni_page_block_type_id"
    t.string "parent_block_id"
    t.integer "position"
    t.jsonb "data", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ns_page_id"], name: "index_ns_page_blocks_on_ns_page_id"
    t.index ["position"], name: "index_ns_page_blocks_on_position"
  end

  create_table "ns_page_resources", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "title"
    t.string "description"
    t.string "type"
    t.string "resource_id"
    t.uuid "ns_page_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ns_page_id"], name: "index_ns_page_resources_on_ns_page_id"
  end

  create_table "ns_pages", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name"
    t.string "description"
    t.string "ni_page_type_class"
    t.string "legacy_ni_page_type_id"
    t.string "default_child_ni_page_type_class"
    t.uuid "parent_id"
    t.integer "position"
    t.jsonb "theme_config", default: {}, null: false
    t.datetime "published_at"
    t.string "visibility"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "index_ns_pages_on_parent_id"
    t.index ["position"], name: "index_ns_pages_on_position"
  end

  create_table "ns_permissions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "ni_workspace_id"
    t.string "ni_resource_id"
    t.jsonb "ni_action_ids"
    t.datetime "starts_at", precision: nil
    t.datetime "ends_at", precision: nil
    t.uuid "ns_role_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "state"
    t.uuid "updated_by"
    t.index ["ns_role_id"], name: "index_ns_permissions_on_ns_role_id"
  end

  create_table "ns_role_assignments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "ns_role_id", null: false
    t.uuid "ns_user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "state"
    t.uuid "assigner_id"
    t.datetime "starts_at", precision: nil
    t.datetime "ends_at", precision: nil
    t.index ["ns_role_id"], name: "index_ns_role_assignments_on_ns_role_id"
    t.index ["ns_user_id"], name: "index_ns_role_assignments_on_ns_user_id"
  end

  create_table "ns_roles", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "description"
    t.string "ns_role_slug"
    t.boolean "core_niiwin_role", default: false
  end

  create_table "ns_route_hierarchies", id: false, force: :cascade do |t|
    t.uuid "ancestor_id", null: false
    t.uuid "descendant_id", null: false
    t.integer "generations", null: false
    t.index ["ancestor_id", "descendant_id", "generations"], name: "ns_route_anc_desc_idx", unique: true
    t.index ["descendant_id"], name: "ns_route_desc_idx"
  end

  create_table "ns_routes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "path"
    t.string "action", null: false
    t.uuid "parent_id"
    t.integer "position"
    t.string "redirect_status"
    t.uuid "redirect_to_ns_route_id"
    t.string "redirect_to_url"
    t.uuid "render_ns_page_id"
    t.string "root_for_ni_workspace_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["action"], name: "index_ns_routes_on_action"
    t.index ["parent_id"], name: "index_ns_routes_on_parent_id"
    t.index ["path"], name: "index_ns_routes_on_path"
    t.index ["redirect_to_ns_route_id"], name: "index_ns_routes_on_redirect_to_ns_page_route_id"
    t.index ["render_ns_page_id"], name: "index_ns_routes_on_render_ns_page_id"
  end

  create_table "ns_users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email"
    t.string "first_name"
    t.string "last_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "encrypted_password", limit: 128
    t.string "confirmation_token", limit: 128
    t.string "remember_token", limit: 128
    t.index ["email"], name: "index_ns_users_on_email"
    t.index ["remember_token"], name: "index_ns_users_on_remember_token"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "ni_data_exports", "ns_users", column: "started_by_ns_user_id"
  add_foreign_key "ni_patch_items", "ni_patches"
  add_foreign_key "ni_spreadsheet_data_imports", "ns_users"
  add_foreign_key "ns_page_blocks", "ns_pages"
  add_foreign_key "ns_permissions", "ns_roles"
  add_foreign_key "ns_role_assignments", "ns_roles"
  add_foreign_key "ns_role_assignments", "ns_users"
end
