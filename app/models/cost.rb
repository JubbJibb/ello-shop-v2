class Cost < ApplicationRecord
  # Category enum
  enum :category, {
    production_cost: 'production_cost',
    packaging_cost: 'packaging_cost',
    bubble_wrap_cost: 'bubble_wrap_cost',
    moisture_bag_cost: 'moisture_bag_cost'
  }
  
  # Validations
  validates :category, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :expense_date, presence: true
  validates :description, length: { maximum: 1000 }
  
  # Scopes
  scope :by_date_range, ->(start_date, end_date) { where(expense_date: start_date..end_date) }
  scope :recent, -> { order(expense_date: :desc, created_at: :desc) }
  
  # Class methods
  def self.category_totals(start_date: nil, end_date: nil)
    costs = all
    costs = costs.by_date_range(start_date, end_date) if start_date && end_date
    
    costs.group(:category).sum(:amount).transform_keys do |key|
      category_mapping[key]
    end
  end
  
  def self.total_amount(start_date: nil, end_date: nil)
    costs = all
    costs = costs.by_date_range(start_date, end_date) if start_date && end_date
    costs.sum(:amount)
  end
  
  def self.category_mapping
    {
      'production_cost' => 'Production Cost',
      'packaging_cost' => 'Packaging Cost',
      'bubble_wrap_cost' => 'Bubble Wrap Cost',
      'moisture_bag_cost' => 'Moisture Bag Cost'
    }
  end
  
  def category_display_name
    self.class.category_mapping[category] || category.humanize
  end
end
