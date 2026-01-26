class CreateSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :settings do |t|
      t.decimal :pork_unit_price, precision: 10, scale: 2, default: 60.0
      t.decimal :chicken_unit_price, precision: 10, scale: 2, default: 60.0
      t.decimal :default_delivery_cost, precision: 10, scale: 2, default: 0.0

      t.timestamps
    end
  end
end
