class Admin::OrdersController < ApplicationController
    before_action :set_order, only: [:show, :edit, :update, :destroy]
  
    def index
      @orders = Order.all.order(created_at: :desc)
    end
  
    def show
      # @order is set by before_action
    end
  
    def new
      @order = Order.new
    end
  
    def create
      @order = Order.new(order_params)
      
      if @order.save
        redirect_to admin_orders_path, notice: 'Order created successfully! 🎉'
      else
        render :new, status: :unprocessable_entity
      end
    end
  
    def edit
      # @order is set by before_action
    end
  
    def update
      if @order.update(order_params)
        redirect_to admin_orders_path, notice: 'Order updated successfully! ✅'
      else
        render :edit, status: :unprocessable_entity
      end
    end
  
    def destroy
      @order.destroy
      redirect_to admin_orders_path, notice: 'Order deleted successfully! 🗑️', status: :see_other
    end
  
    private
  
    def set_order
      @order = Order.find(params[:id])
    end
  
    def order_params
      params.require(:order).permit(
        :order_number,
        :customer_name,
        :customer_phone,
        :customer_line_id,
        :customer_address,
        :delivery_date,
        :pork_quantity,
        :chicken_quantity,
        :total_cost,
        :status,
        :notes
      )
    end
  end
  