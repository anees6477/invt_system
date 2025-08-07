class CreateInventoryLogs < ActiveRecord::Migration[7.1]
  def change
    create_table :inventory_logs do |t|
      t.references :product, null: false, foreign_key: true
      t.string :operation
      t.integer :quantity

      t.timestamps
    end
  end
end
