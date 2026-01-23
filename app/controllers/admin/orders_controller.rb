class Admin::OrdersController < ApplicationController
    before_action :set_order, only: [:show, :edit, :update, :destroy]
    
    def index
      @orders = Order.includes(:order_items)
                     .order(order_date: :desc, id: :desc)
      
      # Filter by status if provided
      @orders = @orders.where(status: params[:status]) if params[:status].present?
      
      # Calculate summary statistics
      @total_orders = @orders.count
      @total_revenue = @orders.sum(&:total_cost)
      @packing_count = Order.where(status: 'packing').count
      @done_count = Order.where(status: 'done').count
    end
    
    def show
    end
    
    def new
      @order = Order.new(order_date: Date.today)
      @order.order_items.build(product_flavor: 'Pork', unit_price: 60)
      @order.order_items.build(product_flavor: 'Chicken', unit_price: 60)
    end
    
    def create
      @order = Order.new(order_params)
      
      if @order.save
        redirect_to admin_orders_path, notice: 'Order created successfully'
      else
        render :new, status: :unprocessable_entity
      end
    end
    
    def edit
    end
    
    def update
      if @order.update(order_params)
        redirect_to admin_orders_path, notice: 'Order updated successfully'
      else
        render :edit, status: :unprocessable_entity
      end
    end
    
    def destroy
      @order.destroy
      redirect_to admin_orders_path, notice: 'Order deleted successfully'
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
  