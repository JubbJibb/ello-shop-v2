class CostCategory < ApplicationRecord
  # Validations
  validates :name, presence: true, uniqueness: true
  validates :category_type, presence: true, inclusion: { in: ['cookie', 'packaging', 'marketing'] }
  validates :display_name, presence: true
  validates :position, presence: true, numericality: { only_integer: true }
  
  # Scopes
  scope :active, -> { where(active: true) }
  scope :by_type, ->(type) { where(category_type: type) }
  scope :ordered, -> { order(:position, :display_name) }
  
  # Class methods
  def self.cookie_categories
    active.by_type('cookie').ordered
  end
  
  def self.packaging_categories
    active.by_type('packaging').ordered
  end
  
  def self.marketing_categories
    active.by_type('marketing').ordered
  end
  
  def self.all_by_type
    {
      'cookie' => cookie_categories,
      'packaging' => packaging_categories,
      'marketing' => marketing_categories
    }
  end
  
  # Instance methods
  def cookie_type?
    category_type == 'cookie'
  end
  
  def packaging_type?
    category_type == 'packaging'
  end
  
  def marketing_type?
    category_type == 'marketing'
  end
end
