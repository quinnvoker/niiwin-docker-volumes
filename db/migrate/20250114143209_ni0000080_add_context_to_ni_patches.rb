class Ni0000080AddContextToNiPatches < ActiveRecord::Migration[6.0]
  def change
    add_column :ni_patches, :context, :string
  end
end
