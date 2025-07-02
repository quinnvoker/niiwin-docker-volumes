class Ni0000160CreateNsPageRoutesAndHierarchies < ActiveRecord::Migration[6.0]
  def change
    create_table "ns_page_routes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
      t.string "path"
      t.string "action", null: false
      t.uuid "parent_id"
      t.integer "position"
      t.string "redirect_status"
      t.uuid "redirect_to_ns_page_route_id"
      t.string "redirect_to_url"
      t.uuid "render_ns_page_id"
      t.string "root_for_ni_workspace_id"
      t.timestamps
      t.index ["action"]
      t.index ["parent_id"]
      t.index ["path"]
      t.index ["redirect_to_ns_page_route_id"]
      t.index ["render_ns_page_id"]
    end

    # Create the related hierarchies table for closure_tree
    create_table "ns_page_route_hierarchies", id: false do |t|
      t.uuid "ancestor_id", null: false
      t.uuid "descendant_id", null: false
      t.integer "generations", null: false
    end
    add_index :ns_page_route_hierarchies, [:ancestor_id, :descendant_id, :generations],
      unique: true,
      name: "ns_page_route_anc_desc_idx"
    add_index :ns_page_route_hierarchies, [:descendant_id], name: "ns_page_route_desc_idx"
  end
end
