class Ni0000210CreateNiDataExports < ActiveRecord::Migration[7.1]
  def change
    create_table :ni_data_exports, id: :uuid do |t|
      t.string :state, null: false
      t.datetime :started_at, null: false
      t.datetime :ended_at
      t.string :path_to_archive
      t.string :recent_schema_versions
      t.references :started_by_ns_user, type: :uuid, index: true, null: false, foreign_key: {to_table: :ns_users}
      t.bigint :total_archive_size_in_bytes
      t.text :error_message

      t.timestamps
    end

    add_index(:ni_data_exports, [:state], unique: true, where: "state = 'in_progress'")
  end
end
