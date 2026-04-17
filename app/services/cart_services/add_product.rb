# frozen_string_literal: true

module CartServices
  class AddProduct
    def self.call(cart:, product_id:, quantity:)
      new(cart: cart, product_id: product_id, quantity: quantity).call
    end

    def initialize(cart:, product_id:, quantity:)
      @cart = cart
      @product_id = product_id
      @quantity = quantity.to_i
    end

    def call
      product = Product.find_by(id: @product_id)
      unless product
        return { success: false,
                 error: I18n.t('services.cart_services.add_product.errors.product_not_found') }
      end
      if @quantity <= 0
        return { success: false,
                 error: I18n.t('services.cart_services.add_product.errors.invalid_quantity') }
      end

      cart_item = @cart.cart_items.find_or_initialize_by(product_id: product.id)

      cart_item.quantity = (cart_item.quantity || 0) + @quantity

      Cart.transaction do
        cart_item.save!
        @cart.update_total!
      end

      { success: true, cart: @cart }
    rescue StandardError => e
      { success: false, error: e.message }
    end
  end
end
