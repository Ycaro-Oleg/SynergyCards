class CreateBoards < ActiveRecord::Migration[8.1]
  def change
    create_table :boards do |t|
      t.string :name
      t.string :slug
      t.string :github_repo
      t.string :webhook_secret
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
    add_index :boards, :slug, unique: true
  end
end
