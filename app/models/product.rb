class Product < ApplicationRecord
    validates :name, presence: true
    validates :flavor, presence: true
    validates :price, presence: true, numericality: { greater_than: 0 }
    
    scope :active, -> { where(active: true) }
    
    def display_name
      "#{name} - #{flavor}"
    end
  end
  