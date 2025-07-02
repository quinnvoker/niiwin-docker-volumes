class Ni0000100RenameNiPatchItemSubjectColumns < ActiveRecord::Migration[6.0]
  def change
    rename_column :ni_patch_items, :operation, :subject_operation
    rename_column :ni_patch_items, :attrs, :subject_attrs
  end
end
