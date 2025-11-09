# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

50.times do |i|
  user = User.create(first_name: "Name-#{i}", last_name: "#{i}", email: "user#{i}@example.com", password: "password", department: User.departments.keys.sample, designation: User.designations.keys.sample, role: User.roles.keys.sample)
 
  5.times do |j|
    bill = Bill.create(amount: rand(10..500), category: Bill.categories.keys.sample, status: Bill.statuses.keys.sample, user: user)
    bill.update(approved_at: Time.now) if bill.approved?
  end
end