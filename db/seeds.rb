# Create users
User.find_or_create_by(email: 'admin@example.com') do |user|
  user.password = 'password'
  user.role = 'admin'
end
User.find_or_create_by(email: 'buyer@example.com') do |user|
  user.password = 'password'
  user.role = 'buyer'
end
puts "Users created: #{User.count}"

# Create categories
electronics = Category.find_or_create_by(name: 'Electronics')
clothing = Category.find_or_create_by(name: 'Clothing')
appliances = Category.find_or_create_by(name: 'Appliances')
puts "Categories created: #{Category.count}"

# Create products
[
  { name: 'Laptop', sku: 'LAP001', description: 'High-performance laptop', category: electronics, price: 999.99, stock: 5 },
  { name: 'T-Shirt', sku: 'TSH001', description: 'Cotton T-shirt', category: clothing, price: 19.99, stock: 20 },
  { name: 'Coffee Maker', sku: 'COF001', description: 'Automatic coffee maker', category: appliances, price: 49.99, stock: 8 },
  { name: 'Headphones', sku: 'HDP001', description: 'Wireless headphones', category: electronics, price: 89.99, stock: 12 },
  { name: 'Jacket', sku: 'JCK001', description: 'Winter jacket', category: clothing, price: 59.99, stock: 15 }
].each do |attrs|
  product = Product.find_or_create_by(sku: attrs[:sku]) do |p|
    p.name = attrs[:name]
    p.description = attrs[:description]
    p.category = attrs[:category]
    p.price = attrs[:price]
    p.stock = attrs[:stock]
  end
  puts product.persisted? ? "Created product: #{product.name}" : "Failed: #{product.errors.full_messages.join(', ')}"
end
puts "Products created: #{Product.count}"