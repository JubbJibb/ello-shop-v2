class Order < ApplicationRecord
    has_many :order_items, dependent: :destroy
    accepts_nested_attributes_for :order_items, 
                                  allow_destroy: true,
                                  reject_if: proc { |attributes| attributes['quantity'].to_i <= 0 }
    
    # Validations
    validates :order_date, presence: true
    validates :customer_name, presence: true
    validates :status, presence: true
    validates :delivery_channel, presence: true
    
    # Enum for status - Rails 8.1.2 syntax with positional arguments
    enum :status, { pending: 0, packing: 1, done: 2, cancelled: 3 }, default: :pending
    
    # Callbacks
    before_create :generate_order_number
    
    # Calculate total cost
    def total_cost
      product_cost = order_items.sum { |item| item.quantity * item.unit_price }
      product_cost + (delivery_cost || 0)
    end
    
    # Get quantity for each flavor
    def pork_quantity
      order_items.where(product_flavor: 'Pork').sum(:quantity)
    end
    
    def chicken_quantity
      order_items.where(product_flavor: 'Chicken').sum(:quantity)
    end
    
    private
    
    def generate_order_number
      # Generate order number like: EL20240123-001
      date_prefix = order_date.strftime('%Y%m%d')
      last_order = Order.where("order_number LIKE ?", "EL#{date_prefix}-%").order(:order_number).last
      
      if last_order
        last_number = last_order.order_number.split('-').last.to_i
        new_number = last_number + 1
      else
        new_number = 1
      end
      
      self.order_number = "EL#{date_prefix}-#{new_number.to_s.rjust(3, '0')}"
    end
  end
  