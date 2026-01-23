class AddProductFieldsToOrders < ActiveRecord::Migration[8.1]
  def change
    add_column :orders, :pork_quantity, :integer
    add_column :orders, :chicken_quantity, :integer
    add_column :orders, :pork_unit_price, :decimal
    add_column :orders, :chicken_unit_price, :decimal
  end
end
