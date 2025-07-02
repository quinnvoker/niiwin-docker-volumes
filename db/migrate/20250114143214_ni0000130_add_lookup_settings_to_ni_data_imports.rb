class Ni0000130AddLookupSettingsToNiDataImports < ActiveRecord::Migration[6.0]
  def change
    add_column :ni_data_imports, :lookup_settings, :jsonb, default: {}
  end
end
