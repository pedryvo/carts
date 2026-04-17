# frozen_string_literal: true

class AddIndexesAndDefaultsToCarts < ActiveRecord::Migration[7.1]
  def change
    change_column_default :carts, :total_price, from: nil, to: 0
    add_index :carts, :abandoned
    add_index :carts, :last_interaction_at
  end
end
