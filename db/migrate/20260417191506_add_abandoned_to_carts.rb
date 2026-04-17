# frozen_string_literal: true

class AddAbandonedToCarts < ActiveRecord::Migration[7.1]
  def change
    add_column :carts, :abandoned, :boolean
    add_column :carts, :last_interaction_at, :datetime
  end
end
