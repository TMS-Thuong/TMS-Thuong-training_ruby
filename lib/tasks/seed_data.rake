# Rake task to seed Posts and Comments
# Usage: rails db:seed_posts_and_comments

namespace :db do
  desc "Seed 1,000,000 posts and up to 5,000 comments per post"
  task seed_posts_and_comments: :environment do
    require 'faker'
    
    puts "=" * 60
    puts "Starting seed process for Posts and Comments"
    puts "=" * 60
    
    # Step 1: Seed Posts
    puts "\n[Step 1/2] Seeding Posts..."
    load Rails.root.join('db/fixtures/001_posts.rb')
    
    # Step 2: Seed Comments
    puts "\n[Step 2/2] Seeding Comments..."
    load Rails.root.join('db/fixtures/002_comments.rb')
    
    puts "\n" + "=" * 60
    puts "Seed completed!"
    puts "  Total Posts: #{Post.count}"
    puts "  Total Comments: #{Comment.count}"
    puts "  Posts with comments: #{Post.where('comment_count > 0').count}"
    puts "=" * 60
  end
  
  desc "Seed only Posts (1,000,000 posts)"
  task seed_posts: :environment do
    require 'faker'
    load Rails.root.join('db/fixtures/001_posts.rb')
  end
  
  desc "Seed only Comments (up to 5,000 per post)"
  task seed_comments: :environment do
    require 'faker'
    load Rails.root.join('db/fixtures/002_comments.rb')
  end
end




