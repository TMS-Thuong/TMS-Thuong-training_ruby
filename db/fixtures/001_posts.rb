# Seed data for Posts
# 1,000,000 posts with faker data
# Run with: rails db:seed_fu

require 'faker'

# Check if posts already exist
if Post.count >= 1_000_000
  puts "✓ Posts already seeded (#{Post.count} posts)"
else
  batch_size = 10_000
  total_posts = 1_000_000
  existing_count = Post.count
  remaining = total_posts - existing_count
  
  if remaining > 0
    total_batches = (remaining.to_f / batch_size).ceil
    
    # Get all user IDs (or create some if needed)
    user_ids = User.pluck(:id)
    user_ids = [User.first&.id] if user_ids.empty?
    user_ids = [nil] if user_ids.empty? # Allow nil user_id
    
    puts "Starting to seed #{remaining} posts in #{total_batches} batches..."
    
    total_batches.times do |batch_num|
      posts_data = []
      
      batch_size.times do |i|
        post_num = existing_count + batch_num * batch_size + i + 1
        break if post_num > total_posts
        
        posts_data << {
          title: Faker::Lorem.sentence(word_count: rand(3..8)),
          body: Faker::Lorem.paragraph(sentence_count: rand(5..15)),
          comment_count: 0,
          user_id: user_ids.sample,
          created_at: Faker::Time.between(from: 1.year.ago, to: Time.current),
          updated_at: Time.current
        }
      end
      
      # Bulk insert
      Post.insert_all(posts_data) if posts_data.any?
      
      if (batch_num + 1) % 10 == 0 || batch_num == total_batches - 1
        created = [(batch_num + 1) * batch_size, remaining].min
        puts "  Progress: #{existing_count + created} / #{total_posts} posts created"
      end
    end
    
    puts "✓ Completed seeding #{Post.count} posts"
  end
end
