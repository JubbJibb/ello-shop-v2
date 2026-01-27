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
    sticker_label_cost: 'sticker_label_cost',  # ค่า Sticker label
    
    # 3. Marketing (ค่า Marketing)
    marketing_cost: 'marketing_cost'
  }
  
  # Validations
  validates :category, presence: true
  validate :category_exists_in_system
  
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :expense_date, presence: true
  validates :description, length: { maximum: 1000 }
  
  # Custom validation for category
  def category_exists_in_system
    return if category.blank?
    
    # Check if category exists in CostCategory table (if it exists)
    if CostCategory.table_exists? && CostCategory.any?
      unless CostCategory.exists?(name: category, active: true)
        errors.add(:category, "is not a valid active category")
      end
    else
      # Fallback to enum validation if CostCategory table doesn't exist or is empty
      valid_categories = self.class.categories.keys.map(&:to_s)
      unless valid_categories.include?(category)
        errors.add(:category, "is not a valid category")
      end
    end
  end
  
  # Validations for cookie cost (dynamic based on category requirements)
  validates :order_date, presence: true, if: -> { requires_order_date? }
  validates :amount_kg, presence: true, numericality: { greater_than: 0 }, if: -> { requires_amount_kg? }
  validates :receive_date, presence: true, if: -> { requires_receive_date? }
  validates :amount_to_pack, presence: true, numericality: { greater_than: 0 }, if: -> { requires_amount_to_pack? }
  validates :product_type, presence: true, if: -> { requires_product_type? }
  
  # Helper methods for dynamic validation
  def requires_order_date?
    cookie_cost? || (cost_category&.requires_order_date == true)
  end
  
  def requires_amount_kg?
    cookie_cost? || (cost_category&.requires_amount_kg == true)
  end
  
  def requires_receive_date?
    cookie_cost? || (cost_category&.requires_receive_date == true)
  end
  
  def requires_amount_to_pack?
    cookie_cost? || (cost_category&.requires_amount_to_pack == true)
  end
  
  def requires_product_type?
    cookie_cost? || (cost_category&.requires_product_type == true)
  end
  
  # Get cost category record
  def cost_category
    return nil unless category.present?
    @cost_category ||= CostCategory.find_by(name: category) if CostCategory.table_exists?
  end
  
  # Scopes
  scope :by_date_range, ->(start_date, end_date) { where(expense_date: start_date..end_date) }
  scope :recent, -> { order(expense_date: :desc, created_at: :desc) }
  scope :cookie_costs, -> { 
    cookie_cat_names = CostCategory.cookie_categories.pluck(:name)
    cookie_cat_names.present? ? where(category: cookie_cat_names) : where(category: 'cookie_cost')
  }
  scope :packaging_costs, -> { 
    packaging_cat_names = CostCategory.packaging_categories.pluck(:name)
    packaging_cat_names.present? ? where(category: packaging_cat_names) : where(category: ['bag_cost', 'box_cost', 'bubble_wrap_cost', 'tape_cost', 'moisture_bag_cost', 'free_gift_cost', 'sticker_label_cost'])
  }
  scope :marketing_costs, -> { 
    marketing_cat_names = CostCategory.marketing_categories.pluck(:name)
    marketing_cat_names.present? ? where(category: marketing_cat_names) : where(category: 'marketing_cost')
  }
  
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
    # Build mapping from database if available, otherwise use fallback
    if CostCategory.table_exists? && CostCategory.any?
      CostCategory.active.pluck(:name, :display_name).to_h
    else
      # Fallback to hardcoded mapping
      {
        'cookie_cost' => 'Cookie Cost',
        'bag_cost' => 'Bag Cost',
        'box_cost' => 'Box Cost',
        'bubble_wrap_cost' => 'Bubble Wrap Cost',
        'tape_cost' => 'Tape Cost',
        'moisture_bag_cost' => 'Moisture Bag Cost',
        'free_gift_cost' => 'Free Gift Cost',
        'sticker_label_cost' => 'Sticker Label Cost',
        'marketing_cost' => 'Marketing Cost'
      }
    end
  end
  
  def self.main_category_mapping
    # Build mapping from database if available, otherwise use fallback
    if CostCategory.table_exists? && CostCategory.any?
      mapping = {}
      CostCategory.active.each do |cat|
        case cat.category_type
        when 'cookie'
          mapping[cat.name] = 'Cookie Cost'
        when 'packaging'
          mapping[cat.name] = 'Packaging & Others'
        when 'marketing'
          mapping[cat.name] = 'Marketing'
        end
      end
      mapping
    else
      # Fallback to hardcoded mapping
      {
        'cookie_cost' => 'Cookie Cost',
        'bag_cost' => 'Packaging & Others',
        'box_cost' => 'Packaging & Others',
        'bubble_wrap_cost' => 'Packaging & Others',
        'tape_cost' => 'Packaging & Others',
        'moisture_bag_cost' => 'Packaging & Others',
        'free_gift_cost' => 'Packaging & Others',
        'sticker_label_cost' => 'Packaging & Others',
        'marketing_cost' => 'Marketing'
      }
    end
  end
  
  def category_display_name
    self.class.category_mapping[category] || category.humanize
  end
  
  def category_color_classes
    # Color mapping for different categories
    color_map = {
      'bag_cost' => 'bg-blue-100 text-blue-700 border-blue-300',
      'box_cost' => 'bg-purple-100 text-purple-700 border-purple-300',
      'bubble_wrap_cost' => 'bg-pink-100 text-pink-700 border-pink-300',
      'tape_cost' => 'bg-yellow-100 text-yellow-700 border-yellow-300',
      'moisture_bag_cost' => 'bg-green-100 text-green-700 border-green-300',
      'free_gift_cost' => 'bg-orange-100 text-orange-700 border-orange-300',
      'sticker_label_cost' => 'bg-indigo-100 text-indigo-700 border-indigo-300',
      'ribbon_cost' => 'bg-cyan-100 text-cyan-700 border-cyan-300'
    }
    
    # Default color if category not found
    color_map[category] || 'bg-gray-100 text-gray-700 border-gray-300'
  end
  
  # Class method to get color classes for a category name
  def self.category_color_classes_for(category_name)
    color_map = {
      'bag_cost' => 'bg-blue-100 text-blue-700 border-blue-300',
      'box_cost' => 'bg-purple-100 text-purple-700 border-purple-300',
      'bubble_wrap_cost' => 'bg-pink-100 text-pink-700 border-pink-300',
      'tape_cost' => 'bg-yellow-100 text-yellow-700 border-yellow-300',
      'moisture_bag_cost' => 'bg-green-100 text-green-700 border-green-300',
      'free_gift_cost' => 'bg-orange-100 text-orange-700 border-orange-300',
      'sticker_label_cost' => 'bg-indigo-100 text-indigo-700 border-indigo-300',
      'ribbon_cost' => 'bg-cyan-100 text-cyan-700 border-cyan-300'
    }
    
    color_map[category_name] || 'bg-gray-100 text-gray-700 border-gray-300'
  end
  
  def main_category
    self.class.main_category_mapping[category] || 'Other'
  end
  
  def is_cookie_cost?
    cookie_cost?
  end
end
