class CreateSessionTokens < ActiveRecord::Migration[7.1]
  def change
    create_table :session_tokens do |t|
      t.string :refresh_token_digest, null: false
      t.string :access_token_digest, null: false
      t.references :user, null: false, foreign_key: true, index: false
      t.datetime :expires_at, null: false
      t.datetime :revoked_at

      t.timestamps
    end

    add_index :session_tokens, :user_id, name: "idx_session_tokens_user_id"
    add_index :session_tokens, :refresh_token_digest, unique: true, name: "idx_session_tokens_refresh_token_digest"
    add_index :session_tokens, :access_token_digest, unique: true, name: "idx_session_tokens_access_token_digest"
    add_index :session_tokens, :expires_at, name: "idx_session_tokens_expires_at"
  end
end

