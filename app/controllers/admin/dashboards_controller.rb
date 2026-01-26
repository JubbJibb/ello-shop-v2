class Admin::DashboardsController < ApplicationController
  def index
    @orders = Order.all.order(created_at: :desc)
    
    # Get date range (last 30 days by default)
    @start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : 30.days.ago.to_date
    @end_date = params[:end_date].present? ? Date.parse(params[:end_date]) : Date.today
    
    # Filter orders by date range
    filtered_orders = @orders.where(created_at: @start_date.beginning_of_day..@end_date.end_of_day)
    
    # Group orders by date and status for timeline graph
    @timeline_data = build_timeline_data(filtered_orders)
    
    # Calculate statistics
    @total_orders = @orders.count
    @pending_count = @orders.where(status: :pending).count
    @preparing_count = @orders.where(status: :preparing).count
    @ready_count = @orders.where(status: :ready).count
    @delivered_count = @orders.where(status: :delivered).count
    @total_revenue = @orders.sum(:total_cost) || 0
  end
  
  private
  
  def build_timeline_data(orders)
    # Initialize all dates in range with zero counts
    date_range = (@start_date..@end_date).to_a
    timeline = {}
    
    date_range.each do |date|
      timeline[date.strftime('%Y-%m-%d')] = {
        'pending' => 0,
        'preparing' => 0,
        'ready' => 0,
        'delivered' => 0,
        'cancelled' => 0
      }
    end
    
    # Group orders by creation date and status
    orders.each do |order|
      date_key = order.created_at.to_date.strftime('%Y-%m-%d')
      status_key = order.status.to_s
      
      # Only count if date is in range
      if timeline[date_key]
        timeline[date_key][status_key] = (timeline[date_key][status_key] || 0) + 1
      end
    end
    
    timeline
  end
end
