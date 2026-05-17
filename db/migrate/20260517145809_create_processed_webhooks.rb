class CreateProcessedWebhooks < ActiveRecord::Migration[8.1]
  def change
    create_table :processed_webhooks do |t|
      t.string :delivery_id

      t.timestamps
    end
    add_index :processed_webhooks, :delivery_id, unique: true
  end
end
