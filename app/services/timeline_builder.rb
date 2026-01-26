class TimelineBuilder
  def self.build(orders, start_date, end_date)
    date_range = (start_date..end_date).to_a
    timeline = {}

    # Initialize all dates in range with zero counts
    date_range.each do |date|
      timeline[date.strftime('%Y-%m-%d')] = 0
    end

    # Group orders by order date and count total orders per date
    orders.each do |order|
      date_key = order.order_date.strftime('%Y-%m-%d')

      if timeline[date_key]
        timeline[date_key] = (timeline[date_key] || 0) + 1
      end
    end

    timeline
  end
end
