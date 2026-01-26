class TimelineBuilder
  def self.build(orders, start_date, end_date)
    date_range = (start_date..end_date).to_a
    timeline = {}

    # Initialize all dates in range with zero counts
    date_range.each do |date|
      timeline[date.strftime('%Y-%m-%d')] = {
        'pending' => 0,
        'preparing' => 0,
        'ready' => 0,
        'delivered' => 0,
        'cancelled' => 0
      }
    end

    # Group orders by creation date and status
    orders.each do |order|
      date_key = order.created_at.to_date.strftime('%Y-%m-%d')
      status_key = order.status.to_s

      if timeline[date_key]
        timeline[date_key][status_key] = (timeline[date_key][status_key] || 0) + 1
      end
    end

    timeline
  end
end
