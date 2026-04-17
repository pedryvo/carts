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
      
      return { success: false, error: I18n.t('services.cart_services.remove_product.errors.product_not_found') } unless cart_item

      Cart.transaction do
        cart_item.destroy!
        update_cart_total!
      end

      { success: true, cart: @cart }
    rescue StandardError => e
      { success: false, error: e.message }
    end

    private

    def update_cart_total!
      total = @cart.cart_items.reload.includes(:product).sum { |item| item.quantity * item.product.price }
      @cart.update!(total_price: total, last_interaction_at: Time.current, abandoned: false)
    end
  end
end
