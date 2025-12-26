# Seed data for Comments
# Each post has up to 5,000 comments
# Run with: rails db:seed_fu

require 'faker'

max_comments_per_post = 5_000
batch_size = 1_000

total_posts = Post.count

if total_posts == 0
  puts "⚠ No posts found. Please seed posts first."
else
  puts "Starting to seed comments for #{total_posts} posts..."
  puts "Each post will have 0 to #{max_comments_per_post} comments"
  puts "⚠ This may take a long time. Estimated: ~#{total_posts * 2500 / 1_000_000}M comments"
  
  # Get all user IDs
  user_ids = User.pluck(:id)
  user_ids = [nil] if user_ids.empty? # Allow nil user_id
  
  # Process posts in batches
  total_batches = (total_posts.to_f / batch_size).ceil
  total_comments_created = 0
  
  total_batches.times do |batch_num|
    post_ids = Post.offset(batch_num * batch_size).limit(batch_size).pluck(:id)
    
    post_ids.each do |post_id|
      # Random number of comments per post (0 to 5,000)
      num_comments = rand(0..max_comments_per_post)
      next if num_comments == 0
      
      comments_data = []
      
      num_comments.times do
        comments_data << {
          content: Faker::Lorem.paragraph(sentence_count: rand(2..8)),
          post_id: post_id,
          user_id: user_ids.sample,
          created_at: Faker::Time.between(from: 1.year.ago, to: Time.current),
          updated_at: Time.current
        }
      end
      
      # Bulk insert comments for this post
      Comment.insert_all(comments_data) if comments_data.any?
      total_comments_created += comments_data.size
    end
    
    # Progress update every 10 batches
    if (batch_num + 1) % 10 == 0 || batch_num == total_batches - 1
      processed = [(batch_num + 1) * batch_size, total_posts].min
      puts "  Progress: #{processed} / #{total_posts} posts processed (#{total_comments_created} comments created)"
    end
  end
  
  puts "✓ Completed seeding comments"
  puts "  Total comments: #{Comment.count}"
  puts "  Note: comment_count will be synced by Sidekiq job"
end
