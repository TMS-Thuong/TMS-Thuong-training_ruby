class CreatePosts < ActiveRecord::Migration[7.1]
  def change
    create_table :posts do |t|
      t.string :title, null: false
      t.text :body
      t.bigint :comment_count, default: 0, null: false
      t.references :user, null: true, foreign_key: true, index: false

      t.timestamps
    end

    add_index :posts, :user_id, name: "idx_posts_user_id"
    add_index :posts, :created_at, name: "idx_posts_created_at"
    add_index :posts, :comment_count, name: "idx_posts_comment_count"
  end
end

