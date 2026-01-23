namespace :orders do
  desc "Backfill missing order numbers"
  task backfill_order_numbers: :environment do
    orders_without_numbers = Order.where(order_number: nil).order(:order_date, :created_at)
    
    puts "Found #{orders_without_numbers.count} orders without order numbers"
    
    orders_without_numbers.each do |order|
      date_prefix = order.order_date.strftime("%Y%m%d")
      
      # Find the last order number for this date
      last_order = Order.where("order_number LIKE ?", "EL#{date_prefix}-%")
                        .where.not(id: order.id)
                        .order(order_number: :desc)
                        .first
      
      if last_order && last_order.order_number =~ /EL#{date_prefix}-(\d+)/
        sequence = $1.to_i + 1
      else
        sequence = 1
      end
      
      order_number = "EL#{date_prefix}-#{sequence.to_s.rjust(3, '0')}"
      
      if order.update(order_number: order_number)
        puts "✅ Updated Order ID #{order.id} with number: #{order_number}"
      else
        puts "❌ Failed to update Order ID #{order.id}: #{order.errors.full_messages.join(', ')}"
      end
    end
    
    puts "\n✨ Backfill complete!"
  end
end
