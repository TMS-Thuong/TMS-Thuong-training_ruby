class CreateComments < ActiveRecord::Migration[7.1]
  def change
    create_table :comments do |t|
      t.text :content, null: false
      t.references :post, null: false, foreign_key: true, index: false
      t.references :user, null: true, foreign_key: true, index: false

      t.timestamps
    end

    add_index :comments, :post_id, name: "idx_comments_post_id"
    add_index :comments, :user_id, name: "idx_comments_user_id"
    add_index :comments, [:post_id, :created_at, :id], name: "idx_comments_post_created_id"
  end
end

