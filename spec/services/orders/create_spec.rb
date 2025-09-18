require "rails_helper"

RSpec.describe Orders::Create do
  subject(:service) { described_class.new(workspace: workspace, params: params, user: user) }

  let(:workspace) { create(:workspace) }
  let(:user) { create(:user, workspace: workspace) }
  let(:params) { { line_items: [{ product_id: product.id, quantity: 2 }], shipping_address: build(:address).attributes } }
  let(:product) { create(:product, workspace: workspace, price_cents: 5000) }

  before do
    allow(PaymentGateway).to receive(:authorize).and_return(double(success?: true, authorization_code: "AUTH_123"))
    allow(Inventory::Deduct).to receive_message_chain(:new, :call!)
  end

  describe "#call" do
    it "creates an order with authorized payment" do
      order = service.call
      expect(order).to be_persisted
      expect(order.payment_status).to eq("authorized")
    end

    it "sends order confirmation" do
      expect { service.call }.to have_enqueued_mail(Notifications::OrderConfirmed)
    end

    context "when payment fails" do
      before { allow(PaymentGateway).to receive(:authorize).and_return(double(success?: false, error_message: "Declined")) }

      it "rolls back the transaction" do
        expect { service.call }.to raise_error(Treasury::PaymentError)
          .and not_change(Order, :count)
      end
    end
  end
end
