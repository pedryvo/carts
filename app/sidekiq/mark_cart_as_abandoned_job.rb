class MarkCartAsAbandonedJob
  include Sidekiq::Job

  def perform(*args)
    Cart.abandonable.update_all(abandoned: true, updated_at: Time.current)
    Cart.removable.destroy_all
  end
end
