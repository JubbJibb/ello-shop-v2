class RevenueCalculator
  def self.pork_revenue(orders)
    orders.sum { |order| (order.pork_quantity || 0) * (order.pork_unit_price || 0) }
  end

  def self.chicken_revenue(orders)
    orders.sum { |order| (order.chicken_quantity || 0) * (order.chicken_unit_price || 0) }
  end

  def self.delivery_revenue(orders)
    orders.sum(:delivery_cost) || 0
  end

  def self.total_revenue(orders)
    pork_revenue(orders) + chicken_revenue(orders) + delivery_revenue(orders)
  end
end
