class CommentCountSyncJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: :polynomially_longer, attempts: 5

  def perform(post_id)
    lock_key = "comment_count_sync:#{post_id}"
    lock_timeout = 10 # seconds

    if acquire_lock(lock_key, lock_timeout)
      begin
        sync_comment_count(post_id)
      ensure
        release_lock(lock_key)
      end
    else
      raise "Failed to acquire lock for post_id: #{post_id}"
    end
  end

  private

  def sync_comment_count(post_id)
    post = Post.find_by(id: post_id)
    return if post.nil?

    actual_count = Comment.where(post_id: post_id).count
    post.update_columns(comment_count: actual_count, updated_at: Time.current)
  end

  def acquire_lock(lock_key, timeout)
    redis = redis_connection
    lock_value = SecureRandom.uuid

    result = redis.set(lock_key, lock_value, nx: true, ex: timeout)

    if result
      @lock_value = lock_value
      @lock_key = lock_key
      true
    else
      false
    end
  end

  def release_lock(lock_key)
    redis = redis_connection

    lua_script = <<~LUA
      if redis.call("get", KEYS[1]) == ARGV[1] then
        return redis.call("del", KEYS[1])
      else
        return 0
      end
    LUA

    redis.eval(lua_script, keys: [lock_key], argv: [@lock_value])
  end

  def redis_connection
    @redis ||= begin
      redis_url = ENV.fetch("REDIS_URL", "redis://localhost:6379/0")
      Redis.new(url: redis_url)
    end
  end
end

