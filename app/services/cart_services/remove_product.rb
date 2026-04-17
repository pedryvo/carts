# frozen_string_literal: true

module CartServices
  class RemoveProduct
    def self.call(cart:, product_id:)
      new(cart: cart, product_id: product_id).call
    end

    def initialize(cart:, product_id:)
      @cart = cart
      @product_id = product_id
    end

    def call
      cart_item = @cart.cart_items.find_by(product_id: @product_id)

      unless cart_item
        return { success: false,
                 error: I18n.t('services.cart_services.remove_product.errors.product_not_found') }
      end

      Cart.transaction do
        cart_item.destroy!
        @cart.update_total!
      end

      { success: true, cart: @cart }
    rescue StandardError => e
      { success: false, error: e.message }
    end
  end
end
