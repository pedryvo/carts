# frozen_string_literal: true

class CartsController < ApplicationController
  before_action :set_cart

  def show; end

  def create
    @cart ||= Cart.create!(total_price: 0)
    session[:cart_id] = @cart.id

    result = CartServices::AddProduct.call(
      cart: @cart,
      product_id: params[:product_id],
      quantity: params[:quantity]
    )

    if result[:success]
      render :show, status: :ok
    else
      render json: { error: result[:error] }, status: :unprocessable_entity
    end
  end

  alias add_item create

  def remove_item
    result = CartServices::RemoveProduct.call(
      cart: @cart,
      product_id: params[:product_id]
    )

    if result[:success]
      render :show, status: :ok
    else
      render json: { error: result[:error] }, status: :unprocessable_entity
    end
  end

  private

  def set_cart
    @cart = Cart.find_by(id: session[:cart_id])
  end
end
