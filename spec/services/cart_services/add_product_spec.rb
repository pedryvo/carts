# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CartServices::AddProduct do
  describe '#call' do
    let(:cart) { create(:cart) }
    let(:product) { create(:product, price: 10.0) }

    context 'when adding a new product to the cart' do
      it 'adds the product and updates the total price' do
        result = described_class.call(cart: cart, product_id: product.id, quantity: 2)

        expect(result[:success]).to be_truthy
        expect(result[:cart]).to eq(cart)

        expect(cart.cart_items.count).to eq(1)
        expect(cart.cart_items.first.quantity).to eq(2)
        expect(cart.total_price).to eq(20.0)
      end
    end

    context 'when adding an existing product' do
      it 'updates the quantity' do
        described_class.call(cart: cart, product_id: product.id, quantity: 1)
        described_class.call(cart: cart, product_id: product.id, quantity: 2)

        expect(cart.cart_items.count).to eq(1)
        expect(cart.cart_items.first.quantity).to eq(3)
        expect(cart.total_price).to eq(30.0)
      end
    end

    context 'when product does not exist' do
      it 'returns an error' do
        result = described_class.call(cart: cart, product_id: -1, quantity: 1)

        expect(result[:success]).to be_falsey
        expect(result[:error]).to eq('Product not found')
      end
    end

    context 'when quantity is invalid' do
      it 'returns an error' do
        result = described_class.call(cart: cart, product_id: product.id, quantity: 0)

        expect(result[:success]).to be_falsey
        expect(result[:error]).to eq('Quantity must be greater than 0')
      end
    end
  end
end
