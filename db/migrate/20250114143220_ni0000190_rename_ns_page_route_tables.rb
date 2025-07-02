class Ni0000190RenameNsPageRouteTables < ActiveRecord::Migration[7.0]
  def change
    rename_column :ns_page_routes, :redirect_to_ns_page_route_id, :redirect_to_ns_route_id
    rename_index :ns_page_route_hierarchies, :ns_page_route_anc_desc_idx, :ns_route_anc_desc_idx
    rename_index :ns_page_route_hierarchies, :ns_page_route_desc_idx, :ns_route_desc_idx
    rename_index :ns_page_routes, :index_ns_page_routes_on_action, :index_ns_routes_on_action
    rename_index :ns_page_routes, :index_ns_page_routes_on_parent_id, :index_ns_routes_on_parent_id
    rename_index :ns_page_routes, :index_ns_page_routes_on_path, :index_ns_routes_on_path
    rename_index :ns_page_routes, :index_ns_page_routes_on_redirect_to_ns_page_route_id, :index_ns_routes_on_redirect_to_ns_page_route_id
    rename_index :ns_page_routes, :index_ns_page_routes_on_render_ns_page_id, :index_ns_routes_on_render_ns_page_id

    rename_table :ns_page_routes, :ns_routes
    rename_table :ns_page_route_hierarchies, :ns_route_hierarchies
  end
end
