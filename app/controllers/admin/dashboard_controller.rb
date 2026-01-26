class Admin::DashboardController < ApplicationController
  include Filterable

  def index
    # Get date range (last 30 days by default)
    @start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : 30.days.ago.to_date
    @end_date = params[:end_date].present? ? Date.parse(params[:end_date]) : Date.today
    
    @orders = Order.all.order(created_at: :desc)
    filtered_orders = @orders.where(created_at: @start_date.beginning_of_day..@end_date.end_of_day)
    
    # Build timeline data
    @timeline_data = TimelineBuilder.build(filtered_orders, @start_date, @end_date)
    
    # Calculate statistics
    @total_orders = @orders.count
    @pending_count = @orders.where(status: :pending).count
    @preparing_count = @orders.where(status: :preparing).count
    @ready_count = @orders.where(status: :ready).count
    @delivered_count = @orders.where(status: :delivered).count
    @total_revenue = @orders.sum(:total_cost) || 0
  end
end
