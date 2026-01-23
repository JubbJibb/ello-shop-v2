class Order < ApplicationRecord
  # Enums
  enum :status, {
    pending: 0,
    confirmed: 1,
    preparing: 2,
    out_for_delivery: 3,
    delivered: 4,
    cancelled: 5
  }, default: :pending

  enum :delivery_channel, {
    pickup: 0,
    delivery: 1,
    shipping: 2
  }, default: :delivery

  # Validations
  validates :customer_name, presence: true
  validates :order_date, presence: true
  validates :status, presence: true
  validates :delivery_channel, presence: true

  # Callbacks
  before_validation :set_defaults, on: :create

  private

  def set_defaults
    self.order_date ||= Date.today
    self.status ||= :pending
    self.delivery_channel ||= :delivery
    self.total_cost ||= 0
    self.delivery_cost ||= 0
    self.pork_quantity ||= 0
    self.pork_unit_price ||= 0
    self.chicken_quantity ||= 0
    self.chicken_unit_price ||= 0
  end
end
