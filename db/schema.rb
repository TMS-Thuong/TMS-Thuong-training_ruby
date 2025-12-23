# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2025_12_25_091841) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "comments", force: :cascade do |t|
    t.text "content", null: false
    t.bigint "post_id", null: false
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id", "created_at", "id"], name: "idx_comments_post_created_id"
    t.index ["post_id"], name: "idx_comments_post_id"
    t.index ["user_id"], name: "idx_comments_user_id"
  end

  create_table "posts", force: :cascade do |t|
    t.string "title", null: false
    t.text "body"
    t.bigint "comment_count", default: 0, null: false
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["comment_count"], name: "idx_posts_comment_count"
    t.index ["created_at"], name: "idx_posts_created_at"
    t.index ["user_id"], name: "idx_posts_user_id"
  end

  create_table "session_tokens", force: :cascade do |t|
    t.string "refresh_token_digest", null: false
    t.string "access_token_digest", null: false
    t.bigint "user_id", null: false
    t.datetime "expires_at", null: false
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["access_token_digest"], name: "idx_session_tokens_access_token_digest", unique: true
    t.index ["expires_at"], name: "idx_session_tokens_expires_at"
    t.index ["refresh_token_digest"], name: "idx_session_tokens_refresh_token_digest", unique: true
    t.index ["user_id"], name: "idx_session_tokens_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "idx_users_email", unique: true
  end

  add_foreign_key "comments", "posts"
  add_foreign_key "comments", "users"
  add_foreign_key "posts", "users"
  add_foreign_key "session_tokens", "users"
end
