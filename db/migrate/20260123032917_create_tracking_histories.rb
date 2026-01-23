class CreateTrackingHistories < ActiveRecord::Migration[8.1]
  def change
    create_table :tracking_histories do |t|
      t.references :order, null: false, foreign_key: true
      t.string :status
      t.text :note

      t.timestamps
    end
  end
end
