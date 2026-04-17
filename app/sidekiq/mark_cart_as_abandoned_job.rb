# frozen_string_literal: true

class MarkCartAsAbandonedJob
  include Sidekiq::Job

  def perform(*_args)
    Cart.abandonable.update_all(abandoned: true, updated_at: Time.current)
    Cart.removable.find_each(&:destroy)
  end
end
