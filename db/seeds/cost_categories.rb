# Seed file for Cost Categories
# Run with: rails runner db/seeds/cost_categories.rb

puts "Seeding cost categories..."

# Cookie Cost Categories
CostCategory.find_or_create_by(name: 'cookie_cost') do |cat|
  cat.category_type = 'cookie'
  cat.display_name = 'Cookie Cost'
  cat.description = 'Production cost for cookies'
  cat.active = true
  cat.position = 1
  cat.requires_product_type = true
  cat.requires_order_date = true
  cat.requires_amount_kg = true
  cat.requires_receive_date = true
  cat.requires_amount_to_pack = true
end

# Packaging & Others Categories
packaging_categories = [
  { name: 'bag_cost', display_name: 'Bag Cost', description: 'Bag cost (ค่าถุง)', position: 1 },
  { name: 'box_cost', display_name: 'Box Cost', description: 'Box cost (ค่ากล่อง)', position: 2 },
  { name: 'bubble_wrap_cost', display_name: 'Bubble Wrap Cost', description: 'Bubble wrap cost (ค่า bubble)', position: 3 },
  { name: 'tape_cost', display_name: 'Tape Cost', description: 'Tape cost (ค่า เทป)', position: 4 },
  { name: 'moisture_bag_cost', display_name: 'Moisture Bag Cost', description: 'Moisture bag cost (ค่า ซองกันชื้น)', position: 5 },
  { name: 'free_gift_cost', display_name: 'Free Gift Cost', description: 'Free gift cost (ค่า ของแถม)', position: 6 },
  { name: 'sticker_label_cost', display_name: 'Sticker Label Cost', description: 'Sticker label cost (ค่า Sticker label)', position: 7 }
]

packaging_categories.each do |cat_data|
  CostCategory.find_or_create_by(name: cat_data[:name]) do |cat|
    cat.category_type = 'packaging'
    cat.display_name = cat_data[:display_name]
    cat.description = cat_data[:description]
    cat.active = true
    cat.position = cat_data[:position]
    cat.requires_product_type = false
    cat.requires_order_date = false
    cat.requires_amount_kg = false
    cat.requires_receive_date = false
    cat.requires_amount_to_pack = false
  end
end

# Marketing Category
CostCategory.find_or_create_by(name: 'marketing_cost') do |cat|
  cat.category_type = 'marketing'
  cat.display_name = 'Marketing Cost'
  cat.description = 'Marketing expenses'
  cat.active = true
  cat.position = 1
  cat.requires_product_type = false
  cat.requires_order_date = false
  cat.requires_amount_kg = false
  cat.requires_receive_date = false
  cat.requires_amount_to_pack = false
end

puts "Cost categories seeded successfully!"
puts "Total categories: #{CostCategory.count}"
puts "Cookie categories: #{CostCategory.by_type('cookie').count}"
puts "Packaging categories: #{CostCategory.by_type('packaging').count}"
puts "Marketing categories: #{CostCategory.by_type('marketing').count}"
