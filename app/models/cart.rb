class Cart < ApplicationRecord
  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items

  validates_numericality_of :total_price, greater_than_or_equal_to: 0

  scope :abandonable, -> { where(abandoned: [false, nil]).where('COALESCE(last_interaction_at, created_at) <= ?', 3.hours.ago) }
  scope :removable, -> { where(abandoned: true).where('updated_at <= ?', 7.days.ago) }

  def abandoned?
    !!abandoned
  end

  def update_total!
    total = cart_items.joins(:product).sum('cart_items.quantity * products.price')
    update!(total_price: total, last_interaction_at: Time.current, abandoned: false)
  end

  def mark_as_abandoned
    interaction_time = last_interaction_at || created_at
    if interaction_time <= 3.hours.ago
      update(abandoned: true)
    end
  end

  def remove_if_abandoned
    if abandoned? && updated_at <= 7.days.ago
      destroy
    end
  end
end
