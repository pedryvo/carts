class MarkCartAsAbandonedJob
  include Sidekiq::Job

  def perform(*args)
    Cart.where(abandoned: [false, nil])
        .where('COALESCE(last_interaction_at, created_at) <= ?', 3.hours.ago)
        .find_each(&:mark_as_abandoned)

    Cart.where(abandoned: true)
        .where('updated_at <= ?', 7.days.ago)
        .find_each(&:remove_if_abandoned)
  end
end
