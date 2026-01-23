class Admin::OrdersController < ApplicationController
    before_action :set_order, only: [:show, :edit, :update, :destroy]
  
    def index
      @orders = Order.includes(:order_items).order(created_at: :desc)
    end
  
    def show
    end
  
    def new
      @order = Order.new
      @order.order_items.build  # Initialize one order item
      @order.order_date = Date.today
      @order.status = :pending
    end
  
    def edit
    end
  
    def create
      @order = Order.new(order_params)
  
      if @order.save
        redirect_to admin_orders_path, notice: '✅ Order was successfully created.'
      else
        render :new, status: :unprocessable_entity
      end
    end
  
    def update
      if @order.update(order_params)
        redirect_to admin_order_path(@order), notice: '✅ Order was successfully updated.'
      else
        render :edit, status: :unprocessable_entity
      end
    end
  
    def destroy
      @order.destroy
      redirect_to admin_orders_path, notice: '🗑️ Order was successfully deleted.'
    end
  
    private
  
    def set_order
      @order = Order.find(params[:id])
    end
  
    def order_params
      params.require(:order).permit(
        :order_date,
        :customer_name,
        :customer_address,
        :status,
        :delivery_channel,
        :delivery_date,
        :delivery_cost,
        order_items_attributes: [:id, :product_flavor, :quantity, :unit_price, :_destroy]
      )
    end
  end
