class Admin::DashboardController < ApplicationController
  include Filterable

  def index
    # Get date range (last 30 days by default)
    @start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : 30.days.ago.to_date
    @end_date = params[:end_date].present? ? Date.parse(params[:end_date]) : Date.today
    
    @orders = Order.all.order(created_at: :desc)
    # Filter orders by order_date for timeline chart
    filtered_orders_for_timeline = @orders.where(order_date: @start_date..@end_date)
    
    # Build timeline data based on order_date
    @timeline_data = TimelineBuilder.build(filtered_orders_for_timeline, @start_date, @end_date)
    
    # Calculate order statistics
    @total_orders = @orders.count
    @pending_count = @orders.where(status: :pending).count
    @preparing_count = @orders.where(status: :preparing).count
    @ready_count = @orders.where(status: :ready).count
    @delivered_count = @orders.where(status: :delivered).count
    @cancelled_count = @orders.where(status: :cancelled).count
    
    # Calculate revenue (overall and by product)
    @total_revenue = RevenueCalculator.total_revenue(@orders)
    @pork_revenue = RevenueCalculator.pork_revenue(@orders)
    @chicken_revenue = RevenueCalculator.chicken_revenue(@orders)
    @delivery_revenue = RevenueCalculator.delivery_revenue(@orders)
    
    # Calculate amount sold (quantities)
    @total_pork_sold = @orders.sum(:pork_quantity) || 0
    @total_chicken_sold = @orders.sum(:chicken_quantity) || 0
    @total_products_sold = @total_pork_sold + @total_chicken_sold
    
    # Calculate costs (overall and by category)
    @total_cost = Cost.total_amount
    @cookie_cost = Cost.cookie_costs.sum(:amount)
    @packaging_total = Cost.packaging_costs.sum(:amount)
    @marketing_cost = Cost.marketing_costs.sum(:amount)
    
    # Packaging subcategories (dynamically calculated)
    if CostCategory.table_exists? && CostCategory.packaging_categories.any?
      CostCategory.packaging_categories.each do |cat|
        instance_variable_set("@#{cat.name}", Cost.where(category: cat.name).sum(:amount))
      end
    else
      # Fallback to hardcoded categories
      @bag_cost = Cost.where(category: 'bag_cost').sum(:amount)
      @box_cost = Cost.where(category: 'box_cost').sum(:amount)
      @bubble_wrap_cost = Cost.where(category: 'bubble_wrap_cost').sum(:amount)
      @tape_cost = Cost.where(category: 'tape_cost').sum(:amount)
      @moisture_bag_cost = Cost.where(category: 'moisture_bag_cost').sum(:amount)
      @free_gift_cost = Cost.where(category: 'free_gift_cost').sum(:amount)
      @sticker_label_cost = Cost.where(category: 'sticker_label_cost').sum(:amount)
    end

    # Group orders by status for pie chart interaction
    @orders_by_status = {
      pending: @orders.where(status: :pending).order(created_at: :desc),
      preparing: @orders.where(status: :preparing).order(created_at: :desc),
      ready: @orders.where(status: :ready).order(created_at: :desc),
      delivered: @orders.where(status: :delivered).order(created_at: :desc),
      cancelled: @orders.where(status: :cancelled).order(created_at: :desc)
    }
  end
end
