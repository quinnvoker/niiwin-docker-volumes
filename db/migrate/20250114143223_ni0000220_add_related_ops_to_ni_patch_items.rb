class Ni0000220AddRelatedOpsToNiPatchItems < ActiveRecord::Migration[7.1]
  def change
    add_column :ni_patch_items, :related_ops, :jsonb, default: [], null: false
  end
end
