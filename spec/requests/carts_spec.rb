require 'rails_helper'

RSpec.describe "/cart", type: :request do
  describe "POST /cart" do
    let(:product) { create(:product, name: "Test Product", price: 10.0) }

    context "when adding a product to a new session" do
      it "creates a cart and adds the product" do
        post '/cart', params: { product_id: product.id, quantity: 2 }, as: :json
        
        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        
        expect(json["id"]).to be_present
        expect(json["total_price"]).to eq("20.0")
        expect(json["products"].size).to eq(1)
        expect(json["products"].first["id"]).to eq(product.id)
        expect(json["products"].first["quantity"]).to eq(2)
        expect(json["products"].first["unit_price"]).to eq("10.0")
        expect(json["products"].first["total_price"]).to eq("20.0")
      end
    end

    context "when the product is already in the cart" do
      it "updates the quantity of the existing item" do
        # first request sets session
        post '/cart', params: { product_id: product.id, quantity: 1 }, as: :json
        expect(response).to have_http_status(:ok)
        
        # second request
        post '/cart', params: { product_id: product.id, quantity: 2 }, as: :json
        expect(response).to have_http_status(:ok)
        
        json = JSON.parse(response.body)
        expect(json["total_price"]).to eq("30.0")
        expect(json["products"].first["quantity"]).to eq(3)
        expect(json["products"].first["total_price"]).to eq("30.0")
      end
    end
  end

  describe "POST /cart/add_item" do
    let(:product) { create(:product, name: "Test Product", price: 10.0) }

    it "adds an item to the cart using the alternative endpoint" do
      post '/cart/add_item', params: { product_id: product.id, quantity: 1 }, as: :json
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["products"].size).to eq(1)

      post '/cart/add_item', params: { product_id: product.id, quantity: 2 }, as: :json
      json = JSON.parse(response.body)
      expect(json["products"].first["quantity"]).to eq(3)
      expect(json["total_price"]).to eq("30.0")
    end
  end

  describe "GET /cart" do
    let(:product) { create(:product, name: "Test Product", price: 10.0) }

    context "when cart is empty" do
      it "returns an empty cart" do
        get '/cart', as: :json
        expect(response).to have_http_status(:success)
        json = JSON.parse(response.body)
        expect(json["id"]).to be_present
        expect(json["products"]).to be_empty
        expect(json["total_price"]).to eq("0.0")
      end
    end

    context "when cart has items" do
      it "returns the cart with its items" do
        # Setup using POST to load the session
        post '/cart', params: { product_id: product.id, quantity: 2 }, as: :json
        
        # Now test GET
        get '/cart', as: :json
        expect(response).to have_http_status(:success)
        json = JSON.parse(response.body)
        expect(json["products"].size).to eq(1)
        expect(json["products"].first["id"]).to eq(product.id)
        expect(json["products"].first["quantity"]).to eq(2)
        expect(json["total_price"]).to eq("20.0")
      end
    end
  end

  describe "DELETE /cart/:product_id" do
    let(:product1) { create(:product, name: "Test Product 1", price: 10.0) }
    let(:product2) { create(:product, name: "Test Product 2", price: 20.0) }

    context "when removing an existing product" do
      it "removes the product and returns updated cart" do
        post '/cart', params: { product_id: product1.id, quantity: 2 }, as: :json
        post '/cart', params: { product_id: product2.id, quantity: 1 }, as: :json
        
        expect(CartItem.count).to eq(2)
        
        delete "/cart/#{product1.id}", as: :json
        
        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        
        expect(json["products"].size).to eq(1)
        expect(json["products"].first["id"]).to eq(product2.id)
        expect(json["total_price"]).to eq("20.0")
        expect(CartItem.count).to eq(1)
      end
    end

    context "when removing the last product (cart becomes empty)" do
      it "removes the product and returns an empty cart" do
        post '/cart', params: { product_id: product1.id, quantity: 1 }, as: :json
        
        delete "/cart/#{product1.id}", as: :json
        
        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        
        expect(json["products"]).to be_empty
        expect(json["total_price"]).to eq("0.0")
        expect(CartItem.count).to eq(0)
      end
    end

    context "when removing a product that is not in the cart" do
      it "returns an error" do
        post '/cart', params: { product_id: product1.id, quantity: 1 }, as: :json
        
        delete "/cart/#{product2.id}", as: :json
        
        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        
        expect(json["error"]).to eq("Product not found in the cart")
      end
    end
  end
end
