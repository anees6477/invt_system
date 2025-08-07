class CreateProducts < ActiveRecord::Migration[7.1]
  def change
    create_table :products do |t|
      t.string :name
      t.string :sku
      t.text :description
      t.references :category, null: false, foreign_key: true
      t.decimal :price
      t.integer :stock

      t.timestamps
    end
    add_index :products, :sku, unique: true
  end
end
