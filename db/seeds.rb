# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create test user for authentication testing
test_user = User.find_or_create_by!(email: 'user1@example.com') do |user|
  user.password = 'pw123!'
  user.name = 'Test User'
end

puts "✓ Test user created: #{test_user.email} / pw123!"
