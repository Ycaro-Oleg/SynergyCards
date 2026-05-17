class CreateCardEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :card_events do |t|
      t.string :event_type
      t.string :actor
      t.jsonb :payload
      t.integer :from_column_id
      t.integer :to_column_id
      t.references :card, null: false, foreign_key: true

      t.timestamps
    end
  end
end
