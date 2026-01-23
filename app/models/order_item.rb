class OrderItem < ApplicationRecord
  belongs_to :order
  
  FLAVORS = ['Pork', 'Chicken'].freeze
  
  validates :product_flavor, presence: true, inclusion: { in: FLAVORS }
  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :unit_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  
  def subtotal
    quantity * unit_price
  end
end
