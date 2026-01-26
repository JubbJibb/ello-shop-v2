class Admin::MarginController < ApplicationController
  include Filterable

  def index
    # Date range filtering
    @start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : 30.days.ago.to_date
    @end_date = params[:end_date].present? ? Date.parse(params[:end_date]) : Date.today
    
    # Get orders and costs in date range
    orders = Order.where(created_at: @start_date.beginning_of_day..@end_date.end_of_day)
    costs = Cost.by_date_range(@start_date, @end_date)
    
    # Calculate period revenue
    calculate_period_revenue(orders, costs)
    
    # Calculate all-time totals
    calculate_all_time_totals
  end

  private

  def calculate_period_revenue(orders, costs)
    @pork_revenue = RevenueCalculator.pork_revenue(orders)
    @chicken_revenue = RevenueCalculator.chicken_revenue(orders)
    @delivery_revenue = RevenueCalculator.delivery_revenue(orders)
    @total_revenue = RevenueCalculator.total_revenue(orders)
    
    # Calculate costs by category
    @production_cost = costs.where(category: 'production_cost').sum(:amount)
    @packaging_cost = costs.where(category: 'packaging_cost').sum(:amount)
    @bubble_wrap_cost = costs.where(category: 'bubble_wrap_cost').sum(:amount)
    @moisture_bag_cost = costs.where(category: 'moisture_bag_cost').sum(:amount)
    @total_cost = @production_cost + @packaging_cost + @bubble_wrap_cost + @moisture_bag_cost
    
    # Calculate profit/loss
    @pork_profit = @pork_revenue - (@production_cost * (@pork_revenue / [@total_revenue, 1].max))
    @chicken_profit = @chicken_revenue - (@production_cost * (@chicken_revenue / [@total_revenue, 1].max))
    @total_profit = @total_revenue - @total_cost
    
    # Calculate margins (percentage)
    @pork_margin = @pork_revenue > 0 ? ((@pork_profit / @pork_revenue) * 100) : 0
    @chicken_margin = @chicken_revenue > 0 ? ((@chicken_profit / @chicken_revenue) * 100) : 0
    @total_margin = @total_revenue > 0 ? ((@total_profit / @total_revenue) * 100) : 0
  end

  def calculate_all_time_totals
    all_orders = Order.all
    all_costs = Cost.all
    
    @all_pork_revenue = RevenueCalculator.pork_revenue(all_orders)
    @all_chicken_revenue = RevenueCalculator.chicken_revenue(all_orders)
    @all_delivery_revenue = RevenueCalculator.delivery_revenue(all_orders)
    @all_total_revenue = RevenueCalculator.total_revenue(all_orders)
    
    @all_production_cost = all_costs.where(category: 'production_cost').sum(:amount)
    @all_packaging_cost = all_costs.where(category: 'packaging_cost').sum(:amount)
    @all_bubble_wrap_cost = all_costs.where(category: 'bubble_wrap_cost').sum(:amount)
    @all_moisture_bag_cost = all_costs.where(category: 'moisture_bag_cost').sum(:amount)
    @all_total_cost = @all_production_cost + @all_packaging_cost + @all_bubble_wrap_cost + @all_moisture_bag_cost
    @all_total_profit = @all_total_revenue - @all_total_cost
    @all_total_margin = @all_total_revenue > 0 ? ((@all_total_profit / @all_total_revenue) * 100) : 0
  end
end
