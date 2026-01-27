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
    
    # Product revenue (excluding delivery) for cost allocation
    @product_revenue = @pork_revenue + @chicken_revenue
    
    # Calculate costs by new category structure
    # Cookie costs are already allocated by product_type
    @pork_cookie_cost = costs.cookie_costs.where(product_type: 'pork').sum(:amount)
    @chicken_cookie_cost = costs.cookie_costs.where(product_type: 'chicken').sum(:amount)
    @cookie_cost = @pork_cookie_cost + @chicken_cookie_cost
    
    # Packaging & Others costs (all subcategories - dynamically calculated)
    @packaging_categories = {}
    if CostCategory.table_exists? && CostCategory.packaging_categories.any?
      CostCategory.packaging_categories.each do |cat|
        cost_amount = costs.where(category: cat.name).sum(:amount)
        @packaging_categories[cat.name] = cost_amount
        instance_variable_set("@#{cat.name}", cost_amount)
      end
      @packaging_total = @packaging_categories.values.sum
    else
      # Fallback to hardcoded categories
      @bag_cost = costs.where(category: 'bag_cost').sum(:amount)
      @box_cost = costs.where(category: 'box_cost').sum(:amount)
      @bubble_wrap_cost = costs.where(category: 'bubble_wrap_cost').sum(:amount)
      @tape_cost = costs.where(category: 'tape_cost').sum(:amount)
      @moisture_bag_cost = costs.where(category: 'moisture_bag_cost').sum(:amount)
      @free_gift_cost = costs.where(category: 'free_gift_cost').sum(:amount)
      @sticker_label_cost = costs.where(category: 'sticker_label_cost').sum(:amount)
      @packaging_total = @bag_cost + @box_cost + @bubble_wrap_cost + @tape_cost + @moisture_bag_cost + @free_gift_cost + @sticker_label_cost
      @packaging_categories = {
        'bag_cost' => @bag_cost,
        'box_cost' => @box_cost,
        'bubble_wrap_cost' => @bubble_wrap_cost,
        'tape_cost' => @tape_cost,
        'moisture_bag_cost' => @moisture_bag_cost,
        'free_gift_cost' => @free_gift_cost,
        'sticker_label_cost' => @sticker_label_cost
      }
    end
    
    # Marketing costs
    @marketing_cost = costs.marketing_costs.sum(:amount)
    
    @total_cost = @cookie_cost + @packaging_total + @marketing_cost
    
    # Calculate product revenue shares for cost allocation
    # Use product revenue (not including delivery) as the base for allocation
    if @product_revenue > 0
      @pork_revenue_share = @pork_revenue / @product_revenue
      @chicken_revenue_share = @chicken_revenue / @product_revenue
    else
      # If no product revenue, allocate costs based on which product has revenue
      # If both are zero, allocate equally (50/50)
      if @pork_revenue > 0 && @chicken_revenue == 0
        @pork_revenue_share = 1.0
        @chicken_revenue_share = 0.0
      elsif @chicken_revenue > 0 && @pork_revenue == 0
        @pork_revenue_share = 0.0
        @chicken_revenue_share = 1.0
      else
        # Both are zero - allocate equally
        @pork_revenue_share = 0.5
        @chicken_revenue_share = 0.5
      end
    end
    
    # Allocate costs to products
    # Cookie costs are already allocated by product_type
    @pork_cookie_cost = costs.cookie_costs.where(product_type: 'pork').sum(:amount)
    @chicken_cookie_cost = costs.cookie_costs.where(product_type: 'chicken').sum(:amount)
    
    # Allocate packaging & others costs based on revenue share (dynamically)
    @pork_packaging_breakdown = {}
    @pork_packaging_total = 0
    @packaging_categories.each do |cat_name, cost_amount|
      allocated = cost_amount * @pork_revenue_share
      @pork_packaging_breakdown[cat_name] = allocated
      instance_variable_set("@pork_#{cat_name}", allocated)
      @pork_packaging_total += allocated
    end
    
    # Allocate marketing costs based on revenue share
    @pork_marketing_cost = @marketing_cost * @pork_revenue_share
    
    @pork_total_cost = @pork_cookie_cost + @pork_packaging_total + @pork_marketing_cost
    
    # Allocate packaging & others costs based on revenue share (dynamically)
    @chicken_packaging_breakdown = {}
    @chicken_packaging_total = 0
    @packaging_categories.each do |cat_name, cost_amount|
      allocated = cost_amount * @chicken_revenue_share
      @chicken_packaging_breakdown[cat_name] = allocated
      instance_variable_set("@chicken_#{cat_name}", allocated)
      @chicken_packaging_total += allocated
    end
    
    # Allocate marketing costs based on revenue share
    @chicken_marketing_cost = @marketing_cost * @chicken_revenue_share
    
    @chicken_total_cost = @chicken_cookie_cost + @chicken_packaging_total + @chicken_marketing_cost
    
    # Calculate profit/loss for each product
    @pork_profit = @pork_revenue - @pork_total_cost
    @chicken_profit = @chicken_revenue - @chicken_total_cost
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
    
    @all_cookie_cost = all_costs.cookie_costs.sum(:amount)
    @all_packaging_total = all_costs.packaging_costs.sum(:amount)
    @all_marketing_cost = all_costs.marketing_costs.sum(:amount)
    @all_total_cost = @all_cookie_cost + @all_packaging_total + @all_marketing_cost
    @all_total_profit = @all_total_revenue - @all_total_cost
    @all_total_margin = @all_total_revenue > 0 ? ((@all_total_profit / @all_total_revenue) * 100) : 0
  end
end
