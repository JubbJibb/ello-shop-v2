class CreateCosts < ActiveRecord::Migration[8.1]
  def change
    create_table :costs do |t|
      t.string :category, null: false
      t.decimal :amount, precision: 10, scale: 2, null: false, default: 0.0
      t.text :description
      t.date :expense_date, null: false

      t.timestamps
    end
    
    add_index :costs, :category
    add_index :costs, :expense_date
  end
end
