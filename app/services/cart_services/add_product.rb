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
      return { success: false, error: I18n.t('services.cart_services.add_product.errors.product_not_found') } unless product
      return { success: false, error: I18n.t('services.cart_services.add_product.errors.invalid_quantity') } if @quantity <= 0

      cart_item = @cart.cart_items.find_or_initialize_by(product_id: product.id)

      cart_item.quantity = (cart_item.quantity || 0) + @quantity

      Cart.transaction do
        cart_item.save!
        update_cart_total!
      end

      { success: true, cart: @cart }
    rescue StandardError => e
      { success: false, error: e.message }
    end

    private

    def update_cart_total!
      total = @cart.cart_items.includes(:product).sum { |item| item.quantity * item.product.price }
      @cart.update!(total_price: total, last_interaction_at: Time.current, abandoned: false)
    end
  end
end
