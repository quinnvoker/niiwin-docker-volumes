class Ni0000180AddNsResourcesTables < ActiveRecord::Migration[7.0]
  def change
    create_table "ns_page_resources", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.string "title"
      t.string "description"
      t.string "type"
      t.string "resource_id"
      t.belongs_to :ns_page, type: :uuid

      t.timestamps
    end

    create_table "ns_page_block_resources", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.string "title"
      t.string "description"
      t.string "type"
      t.string "resource_id"
      t.belongs_to :ns_page_block, type: :uuid

      t.timestamps
    end

    create_table "ns_cms_site_resources", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.string "title"
      t.string "description"
      t.string "type"
      t.string "resource_id"
      t.belongs_to :ns_cms_site, type: :uuid

      t.timestamps
    end
  end
end
