class Ni0000120RemoveNiWorkspaceIdFromNsRoles < ActiveRecord::Migration[6.0]
  def change
    remove_column :ns_roles, :ni_workspace_id
  end
end
