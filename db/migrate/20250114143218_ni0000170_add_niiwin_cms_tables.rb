class Ni0000170AddNiiwinCmsTables < ActiveRecord::Migration[7.0]
  def change
    create_table "ns_cms_sites", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.string "name"
      t.string "page_body_format"
      t.string "legacy_url"
      t.string "legacy_site_url"
      t.string "time_zone"
      t.jsonb "data", default: {}, null: false
      t.jsonb "theme_data_fields", default: {}, null: false
      t.timestamps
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
      t.timestamps
      t.index ["parent_id"]
      t.index ["position"]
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
      t.timestamps
      t.index ["ns_page_id"]
      t.index ["position"]
    end
    add_foreign_key :ns_page_blocks, :ns_pages, column: :ns_page_id
  end
end
