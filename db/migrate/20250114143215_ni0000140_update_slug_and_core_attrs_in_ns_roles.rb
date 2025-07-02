class Ni0000140UpdateSlugAndCoreAttrsInNsRoles < ActiveRecord::Migration[6.0]
  def change
    rename_column :ns_roles, :core_ns_role_key, :ns_role_slug
    add_column :ns_roles, :core_niiwin_role, :boolean, default: false
  end
end
