# frozen_string_literal: true

module Orders
  class Result
    attr_reader :order, :error

    def self.success(order)
      new(order: order)
    end

    def self.failure(error)
      new(error: error)
    end

    def success? = @success
    def failure? = !@success

    private

    def initialize(order: nil, error: nil)
      @order   = order
      @error   = error
      @success = error.nil?
    end
  end
end
