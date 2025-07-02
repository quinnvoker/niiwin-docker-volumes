class Ni0000200RenameNiDataImports < ActiveRecord::Migration[7.1]
  def change
    rename_table :ni_data_imports, :ni_spreadsheet_data_imports
  end
end
