class CartsController < ApplicationController
  before_action :set_cart

  def show
  end

  def create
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

  # add_item functions exactly the same as create - adds a product or increments quantity
  alias_method :add_item, :create

  private

  def set_cart
    @cart = Cart.find_by(id: session[:cart_id])
    unless @cart
      @cart = Cart.create!(total_price: 0)
      session[:cart_id] = @cart.id
    end
  end
end
