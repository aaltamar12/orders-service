module Orders
  class Create
    def initialize(workspace:, params:, user:)
      @workspace = workspace
      @params = params
      @user = user
    end

    def call
      order = nil
      ActiveRecord::Base.transaction do
        order = @workspace.orders.create!(@params.slice(:line_items, :shipping_address))
        Payments::Reserve.new(order: order).call!
        Inventory::Deduct.new(order: order).call!
        Notifications::OrderConfirmed.new(order: order, user: @user).deliver_later
      end
      order
    end
  end
end
