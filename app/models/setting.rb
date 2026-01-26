class Setting < ApplicationRecord
  validates :pork_unit_price, presence: true, numericality: { greater_than: 0 }
  validates :chicken_unit_price, presence: true, numericality: { greater_than: 0 }
  validates :default_delivery_cost, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Singleton pattern - ensure only one settings record exists
  def self.instance
    first_or_create! do |setting|
      setting.pork_unit_price = 60.0
      setting.chicken_unit_price = 60.0
      setting.default_delivery_cost = 0.0
    end
  end
end
