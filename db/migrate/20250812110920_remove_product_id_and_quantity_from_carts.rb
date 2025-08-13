class RemoveProductIdAndQuantityFromCarts < ActiveRecord::Migration[7.1]
  def change
    # Transfer existing cart data to cart_items
    reversible do |dir|
      dir.up do
        Cart.find_each do |cart|
          CartItem.create!(
            cart_id: cart.id,
            product_id: cart.product_id,
            quantity: cart.quantity || 1
          ) if cart.product_id.present?
        end
      end
    end

    # Remove product_id and quantity columns
    remove_column :carts, :product_id, :integer if column_exists?(:carts, :product_id)
    remove_column :carts, :quantity, :integer if column_exists?(:carts, :quantity)
  end
end