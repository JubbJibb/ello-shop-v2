class Admin::OrdersController < ApplicationController
    before_action :set_order, only: [:show, :edit, :update, :destroy]
  
    def index
      # Get filter parameters
      @start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : nil
      @end_date = params[:end_date].present? ? Date.parse(params[:end_date]) : nil
      @status_filter = params[:status].presence
      
      # Get sorting parameters
      @sort_by = params[:sort_by].presence || 'created_at'
      @sort_direction = params[:sort_direction].presence || 'desc'
      
      # Validate sort parameters
      valid_sort_columns = ['order_number', 'created_at', 'delivery_date', 'customer_name', 'total_cost', 'status']
      @sort_by = 'created_at' unless valid_sort_columns.include?(@sort_by)
      @sort_direction = 'desc' unless ['asc', 'desc'].include?(@sort_direction)
      
      # Build base query with filters
      @orders_query = Order.all
      
      # Apply date filter
      if @start_date && @end_date
        @orders_query = @orders_query.where(created_at: @start_date.beginning_of_day..@end_date.end_of_day)
      elsif @start_date
        @orders_query = @orders_query.where('created_at >= ?', @start_date.beginning_of_day)
      elsif @end_date
        @orders_query = @orders_query.where('created_at <= ?', @end_date.end_of_day)
      end
      
      # Apply status filter
      if @status_filter.present? && Order.statuses.keys.include?(@status_filter)
        @orders_query = @orders_query.where(status: @status_filter)
      end
      
      # Apply sorting
      @orders_query = @orders_query.order("#{@sort_by} #{@sort_direction}")
      
      # Get total count for pagination
      @total_orders = @orders_query.count
      
      # Pagination
      @page = params[:page]&.to_i || 1
      @page = 1 if @page < 1
      @per_page = 10
      @total_pages = @total_orders > 0 ? (@total_orders.to_f / @per_page).ceil : 1
      @total_pages = 1 if @total_pages < 1
      @page = @total_pages if @page > @total_pages
      
      offset = (@page - 1) * @per_page
      @orders = @orders_query.limit(@per_page).offset(offset)
      
      # For stats cards (unfiltered)
      @all_orders = Order.all
    end
  
    def show
      # @order is set by before_action
    end
  
    def new
      @order = Order.new
      @settings = Setting.instance
      # Set default prices from settings
      @order.pork_unit_price = @settings.pork_unit_price
      @order.chicken_unit_price = @settings.chicken_unit_price
      @order.delivery_cost = @settings.default_delivery_cost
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

    def update_status
      @order = Order.find(params[:id])
      new_status = params[:status]
      
      if Order.statuses.keys.include?(new_status) && @order.update(status: new_status)
        # Preserve filter and sort parameters from the request
        redirect_params = {}
        redirect_params[:start_date] = params[:start_date] if params[:start_date].present?
        redirect_params[:end_date] = params[:end_date] if params[:end_date].present?
        redirect_params[:status] = params[:status_filter] if params[:status_filter].present?
        redirect_params[:page] = params[:page] if params[:page].present?
        redirect_params[:sort_by] = params[:sort_by] if params[:sort_by].present?
        redirect_params[:sort_direction] = params[:sort_direction] if params[:sort_direction].present?
        
        redirect_to admin_orders_path(redirect_params), notice: "Order status updated to #{new_status.humanize}! ✅"
      else
        redirect_to admin_orders_path, alert: 'Failed to update order status.'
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
        :order_date,
        :delivery_date,
        :delivery_channel,
        :delivery_cost,
        :pork_quantity,
        :pork_unit_price,
        :chicken_quantity,
        :chicken_unit_price,
        :total_cost,
        :status,
        :notes
      )
    end
  end
  