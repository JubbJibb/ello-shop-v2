module Admin
  class OrdersController < ApplicationController
    before_action :set_order, only: [:show, :edit, :update, :destroy]

    def index
      @orders = Order.order(created_at: :desc)
    end

    def show
    end

    def new
      @order = Order.new
    end

    def edit
    end

    def create
      @order = Order.new(order_params)
      
      if @order.save
        redirect_to admin_orders_path, notice: '✅ Order was successfully created!'
      else
        render :new, status: :unprocessable_entity
      end
    end

    def update
      if @order.update(order_params)
        redirect_to admin_orders_path, notice: '✅ Order was successfully updated!'
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @order.destroy
      redirect_to admin_orders_path, notice: '🗑️ Order was successfully deleted!'
    end

    private

    def set_order
      @order = Order.find(params[:id])
    end

    def order_params
      params.require(:order).permit(
        :customer_name,
        :customer_address,
        :order_date,
        :delivery_date,
        :delivery_channel,
        :delivery_cost,
        :pork_quantity,
        :pork_unit_price,
        :chicken_quantity,
        :chicken_unit_price,
        :total_cost,
        :status
      )
    end
  end
end
