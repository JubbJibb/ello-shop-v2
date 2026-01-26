class Order < ApplicationRecord
  # Enums
  enum :status, { 
    pending: 0, 
    preparing: 1, 
    ready: 2, 
    delivered: 3, 
    cancelled: 4 
  }, default: :pending

  enum :delivery_channel, { 
    home_delivery: 0, 
    pickup: 1 
  }, default: :home_delivery

  # Validations
  validates :customer_name, presence: true
  validates :customer_address, presence: true
  validates :order_date, presence: true
  validates :delivery_date, presence: true
  validates :pork_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :chicken_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :order_number, uniqueness: true, allow_nil: true

  # Callbacks
  before_create :generate_order_number
  before_validation :set_defaults, on: :create
  before_save :calculate_total

  private

  def set_defaults
    self.status ||= :pending
    self.delivery_channel ||= :home_delivery
    self.pork_quantity ||= 0
    self.chicken_quantity ||= 0
  end

  def calculate_total
    pork_total = (pork_quantity || 0) * 60.0
    chicken_total = (chicken_quantity || 0) * 60.0
    self.total_cost = pork_total + chicken_total
  end

  def generate_order_number
    return if order_number.present?
    
    date_prefix = order_date.strftime("%Y%m%d")
    
    # Find the last order number for this date
    last_order = Order.where("order_number LIKE ?", "EL#{date_prefix}-%")
                      .order(order_number: :desc)
                      .first
    
    if last_order && last_order.order_number =~ /EL#{date_prefix}-(\d+)/
      sequence = $1.to_i + 1
    else
      sequence = 1
    end
    
    self.order_number = "EL#{date_prefix}-#{sequence.to_s.rjust(3, '0')}"
  end
end
