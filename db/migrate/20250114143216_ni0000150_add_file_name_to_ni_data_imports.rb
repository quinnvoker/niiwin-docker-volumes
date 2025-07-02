class Ni0000150AddFileNameToNiDataImports < ActiveRecord::Migration[6.0]
  def change
    add_column :ni_data_imports, :file_name, :string
  end
end
