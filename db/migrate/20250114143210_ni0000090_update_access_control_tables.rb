class Ni0000090UpdateAccessControlTables < ActiveRecord::Migration[6.0]
  def change
    add_column :ns_permissions, :state, :string
    add_column :ns_permissions, :updated_by, :uuid
    add_column :ns_role_assignments, :state, :string
    add_column :ns_role_assignments, :assigner_id, :uuid
    add_column :ns_role_assignments, :starts_at, :datetime
    add_column :ns_role_assignments, :ends_at, :datetime
    add_column :ns_roles, :description, :text
    add_column :ns_roles, :core_ns_role_key, :string
  end
end
