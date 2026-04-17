# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CartItem, type: :model do
  describe 'associations' do
    it 'belongs to a cart' do
      cart_item = build(:cart_item)
      expect(cart_item.cart).to be_present
    end

    it 'belongs to a product' do
      cart_item = build(:cart_item)
      expect(cart_item.product).to be_present
    end
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      cart_item = build(:cart_item)
      expect(cart_item).to be_valid
    end

    it 'is invalid without a quantity greater than 0' do
      cart_item = build(:cart_item, quantity: 0)
      expect(cart_item).not_to be_valid
      expect(cart_item.errors[:quantity]).to include('must be greater than 0')
    end
  end
end
