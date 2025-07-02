class Ni0000110CreateNiDataImports < ActiveRecord::Migration[6.0]
  def change
    create_table :ni_data_imports, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.references :ns_user, null: false, foreign_key: true, type: :uuid
      t.string :state
      t.jsonb :data, default: []
      t.jsonb :mappings, default: []
      t.boolean :first_row_is_col_names
      t.jsonb :statistics, default: {}
    end
  end
end
