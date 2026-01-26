class Cost < ApplicationRecord
  # Product type enum (for cookie cost)
  enum :product_type, {
    pork: 'pork',
    chicken: 'chicken'
  }, prefix: :product
  
  # Category enum - 3 main categories
  enum :category, {
    # 1. Cookie Cost (ต้นทุนค่าคุกกี้)
    cookie_cost: 'cookie_cost',
    
    # 2. Packaging and Others (ค่าแพคเกจและอื่นๆ)
    bag_cost: 'bag_cost',              # ค่าถุง
    box_cost: 'box_cost',              # ค่ากล่อง
    bubble_wrap_cost: 'bubble_wrap_cost',  # ค่า bubble
    tape_cost: 'tape_cost',            # ค่า เทป
    moisture_bag_cost: 'moisture_bag_cost',  # ค่า ซองกันชื้น
    free_gift_cost: 'free_gift_cost',  # ค่า ของแถม
    
    # 3. Marketing (ค่า Marketing)
    marketing_cost: 'marketing_cost'
  }
  
  # Validations
  validates :category, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :expense_date, presence: true
  validates :description, length: { maximum: 1000 }
  
  # Validations for cookie cost
  validates :order_date, presence: true, if: -> { cookie_cost? }
  validates :amount_kg, presence: true, numericality: { greater_than: 0 }, if: -> { cookie_cost? }
  validates :receive_date, presence: true, if: -> { cookie_cost? }
  validates :amount_to_pack, presence: true, numericality: { greater_than: 0 }, if: -> { cookie_cost? }
  validates :product_type, presence: true, if: -> { cookie_cost? }
  
  # Scopes
  scope :by_date_range, ->(start_date, end_date) { where(expense_date: start_date..end_date) }
  scope :recent, -> { order(expense_date: :desc, created_at: :desc) }
  scope :cookie_costs, -> { where(category: 'cookie_cost') }
  scope :packaging_costs, -> { where(category: ['bag_cost', 'box_cost', 'bubble_wrap_cost', 'tape_cost', 'moisture_bag_cost', 'free_gift_cost']) }
  scope :marketing_costs, -> { where(category: 'marketing_cost') }
  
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
      'cookie_cost' => 'Cookie Cost',
      'bag_cost' => 'Bag Cost',
      'box_cost' => 'Box Cost',
      'bubble_wrap_cost' => 'Bubble Wrap Cost',
      'tape_cost' => 'Tape Cost',
      'moisture_bag_cost' => 'Moisture Bag Cost',
      'free_gift_cost' => 'Free Gift Cost',
      'marketing_cost' => 'Marketing Cost'
    }
  end
  
  def self.main_category_mapping
    {
      'cookie_cost' => 'Cookie Cost',
      'bag_cost' => 'Packaging & Others',
      'box_cost' => 'Packaging & Others',
      'bubble_wrap_cost' => 'Packaging & Others',
      'tape_cost' => 'Packaging & Others',
      'moisture_bag_cost' => 'Packaging & Others',
      'free_gift_cost' => 'Packaging & Others',
      'marketing_cost' => 'Marketing'
    }
  end
  
  def category_display_name
    self.class.category_mapping[category] || category.humanize
  end
  
  def main_category
    self.class.main_category_mapping[category] || 'Other'
  end
  
  def is_cookie_cost?
    cookie_cost?
  end
end
