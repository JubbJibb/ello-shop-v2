class AddFieldsToCosts < ActiveRecord::Migration[8.1]
  def change
    add_column :costs, :order_date, :date
    add_column :costs, :amount_kg, :decimal, precision: 10, scale: 2
    add_column :costs, :receive_date, :date
    add_column :costs, :amount_to_pack, :decimal, precision: 10, scale: 2
    add_column :costs, :product_type, :string
  end
end
