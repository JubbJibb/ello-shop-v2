class Order < ApplicationRecord
  has_many :order_items, dependent: :destroy
  accepts_nested_attributes_for :order_items, allow_destroy: true, reject_if: :all_blank

  # Enums for Rails 8.x syntax
  enum :status, {
    pending: 0,
    confirmed: 1,
    preparing: 2,
    out_for_delivery: 3,
    delivered: 4,
    cancelled: 5
  }

  enum :delivery_channel, {
    pickup: 0,
    delivery: 1,
    shipping: 2
  }

  # Validations
  validates :order_date, presence: true
  validates :customer_name, presence: true
  validates :status, presence: true
  validates :delivery_channel, presence: true

  # Set default status
  after_initialize :set_defaults, if: :new_record?

  private

  def set_defaults
    self.status ||= :pending
    self.delivery_channel ||= :delivery
    self.order_date ||= Date.today
  end
end
