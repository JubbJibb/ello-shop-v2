class CreateOrders < ActiveRecord::Migration[7.0]
  def change
    create_table :orders do |t|
      t.string :order_number
      t.date :order_date
      t.string :customer_name
      t.text :customer_address
      t.integer :status, default: 0  # ← Make sure it's integer
      t.string :delivery_channel
      t.date :delivery_date
      t.decimal :delivery_cost, precision: 10, scale: 2

      t.timestamps
    end
    
    add_index :orders, :order_number, unique: true
  end
end
