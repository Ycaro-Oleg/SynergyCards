class CreateCards < ActiveRecord::Migration[8.1]
  def change
    create_table :cards do |t|
      t.string :title
      t.text :body
      t.float :position, null: false, default: 0.0
      t.integer :lock_version, default: 0
      t.integer :github_pr_number
      t.string :github_pr_url
      t.string :github_pr_state
      t.references :column, null: false, foreign_key: true

      t.timestamps
    end
  end
end
