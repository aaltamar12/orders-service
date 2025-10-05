# frozen_string_literal: true

require_relative "result"

module Orders
  class Create
    REQUIRED_PARAMS = %i[item_id quantity payment_token].freeze

    def initialize(user:, params:)
      raise ArgumentError, "user is required" if user.nil?
      @user   = user
      @params = params.transform_keys(&:to_sym)
    end

    # .call — orchestrates payment reservation, order persistence, notification.
    # Returns Orders::Result (never raises for domain failures).
    def call
      validate!
      order = persist_order
      reserve_payment(order)
      notify_user(order)
      Result.success(order)
    rescue ArgumentError => e
      Result.failure(e.message)
    rescue Payments::DeclinedError => e
      Result.failure("Payment declined: #{e.message}")
    end

    private

    def validate!
      missing = REQUIRED_PARAMS.select { |k| @params[k].nil? }
      raise ArgumentError, "Missing params: #{missing.join(', ')}" if missing.any?
      raise ArgumentError, "quantity must be positive" unless @params[:quantity].to_i.positive?
    end

    def persist_order
      Order.new(
        user_id:       @user.id,
        item_id:       @params[:item_id],
        quantity:      @params[:quantity],
        status:        "pending"
      )
    end

    def reserve_payment(order)
      Payments::Reserve.new(
        token:  @params[:payment_token],
        amount: order.total_cents
      ).call
    end

    def notify_user(order)
      OrderMailer.confirmation(user: @user, order: order).deliver_later
    end
  end
end
