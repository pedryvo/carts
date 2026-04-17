# frozen_string_literal: true

require 'rails_helper'

RSpec.describe MarkCartAsAbandonedJob, type: :job do
  describe '#perform' do
    context 'when checking for carts to mark as abandoned' do
      let!(:active_cart) { create(:cart, created_at: 1.hour.ago) }
      let!(:old_cart_no_interaction) { create(:cart, created_at: 4.hours.ago, last_interaction_at: nil) }
      let!(:recently_interacted_cart) { create(:cart, created_at: 4.hours.ago, last_interaction_at: 1.hour.ago) }
      let!(:old_interacted_cart) { create(:cart, created_at: 1.day.ago, last_interaction_at: 4.hours.ago) }

      it 'marks only carts with no interaction for 3 hours as abandoned' do
        described_class.new.perform

        expect(active_cart.reload.abandoned?).to be_falsey
        expect(recently_interacted_cart.reload.abandoned?).to be_falsey

        expect(old_cart_no_interaction.reload.abandoned?).to be_truthy
        expect(old_interacted_cart.reload.abandoned?).to be_truthy
      end
    end

    context 'when checking for abandoned carts to remove' do
      let!(:abandoned_cart_recent) { create(:cart, abandoned: true, updated_at: 6.days.ago) }
      let!(:abandoned_cart_old) { create(:cart, abandoned: true, updated_at: 8.days.ago) }
      let!(:active_cart_old) { create(:cart, abandoned: false, updated_at: 8.days.ago) }

      it 'removes only carts that have been abandoned for > 7 days' do
        expect do
          described_class.new.perform
        end.to change { Cart.count }.by(-1)

        expect(Cart.exists?(abandoned_cart_recent.id)).to be_truthy
        expect(Cart.exists?(active_cart_old.id)).to be_truthy
        expect(Cart.exists?(abandoned_cart_old.id)).to be_falsey
      end
    end
  end
end
