# frozen_string_literal: true

require "ostruct"
require_relative "../../../app/services/orders/create"

RSpec.describe Orders::Create do
  subject(:service) { described_class.new(user: user, params: params) }

  let(:user)   { OpenStruct.new(id: 1, email: "test@example.com") }
  let(:params) { { item_id: 42, quantity: 2, payment_token: "tok_valid" } }

  describe "#call" do
    context "with valid params" do
      it "returns a successful result with an order" do
        result = service.call
        expect(result).to be_success
        expect(result.order).not_to be_nil
      end
    end

    context "when item_id is missing" do
      let(:params) { { quantity: 1, payment_token: "tok_valid" } }

      it "returns a failure result" do
        result = service.call
        expect(result).not_to be_success
        expect(result.error).to match(/item_id/)
      end
    end

    context "when payment is declined" do
      let(:params) { { item_id: 42, quantity: 1, payment_token: "tok_declined" } }

      it "does not create an order" do
        result = service.call
        expect(result).not_to be_success
      end

      it "rolls back inventory reservation" do
        expect_any_instance_of(Payments::Reserve)
          .to receive(:call).and_raise(Payments::DeclinedError)
        expect { service.call }.not_to raise_error
      end
    end

    context "when quantity is zero" do
      let(:params) { { item_id: 42, quantity: 0, payment_token: "tok_valid" } }

      it "rejects with a validation error" do
        result = service.call
        expect(result.error).to match(/quantity/)
      end
    end
  end
end
