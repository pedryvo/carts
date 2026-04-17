# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CartServices::RemoveProduct do
  describe '#call' do
    let(:cart) { create(:cart) }
    let(:product1) { create(:product, price: 10.0) }
    let(:product2) { create(:product, price: 20.0) }

    context 'when removing an existing product' do
      before do
        CartServices::AddProduct.call(cart: cart, product_id: product1.id, quantity: 1)
        CartServices::AddProduct.call(cart: cart, product_id: product2.id, quantity: 1)
      end

      it 'removes the product and updates the total price' do
        result = described_class.call(cart: cart, product_id: product1.id)

        expect(result[:success]).to be_truthy
        expect(result[:cart]).to eq(cart)

        expect(cart.cart_items.count).to eq(1)
        expect(cart.cart_items.first.product).to eq(product2)
        expect(cart.total_price).to eq(20.0)
      end
    end

    context 'when product does not exist in cart' do
      it 'returns an error' do
        result = described_class.call(cart: cart, product_id: product1.id)

        expect(result[:success]).to be_falsey
        expect(result[:error]).to eq('Product not found in the cart')
      end
    end
  end
end
