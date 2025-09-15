module Payments
  class Reserve
    def initialize(order:)
      @order = order
    end

    def call!
      raise ArgumentError, "Order must have a total" if @order.total_cents.nil?

      result = PaymentGateway.authorize(
        amount_cents: @order.total_cents,
        currency: @order.currency,
        customer_id: @order.workspace.payment_customer_id
      )

      raise Treasury::PaymentError, result.error_message unless result.success?

      @order.update!(
        payment_authorization_code: result.authorization_code,
        payment_status: "authorized"
      )
    end
  end
end
