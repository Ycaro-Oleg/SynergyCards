class CreateColumnMappings < ActiveRecord::Migration[8.1]
  def change
    create_table :column_mappings do |t|
      t.string :github_event
      t.references :board, null: false, foreign_key: true
      t.references :column, null: false, foreign_key: true

      t.timestamps
    end
  end
end
