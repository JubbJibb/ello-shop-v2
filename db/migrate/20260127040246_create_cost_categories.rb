class CreateCostCategories < ActiveRecord::Migration[8.1]
  def change
    create_table :cost_categories do |t|
      t.string :name, null: false, index: { unique: true }
      t.string :category_type, null: false  # 'cookie', 'packaging', 'marketing'
      t.string :display_name, null: false
      t.text :description
      t.boolean :active, default: true, null: false
      t.integer :position, default: 0
      t.boolean :requires_product_type, default: false  # For cookie costs
      t.boolean :requires_order_date, default: false
      t.boolean :requires_amount_kg, default: false
      t.boolean :requires_receive_date, default: false
      t.boolean :requires_amount_to_pack, default: false

      t.timestamps
    end
    
    add_index :cost_categories, :category_type
    add_index :cost_categories, :active
    add_index :cost_categories, :position
  end
end
