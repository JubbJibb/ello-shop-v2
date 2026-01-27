class Admin::CostsController < ApplicationController
  include Filterable

  before_action :set_cost, only: [:show, :edit, :update, :destroy]

  def index
    # Date range filtering (default to last 30 days)
    @start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : 30.days.ago.to_date
    @end_date = params[:end_date].present? ? Date.parse(params[:end_date]) : Date.today

    # Filter costs by date range
    @costs = Cost.by_date_range(@start_date, @end_date).recent

    # Category filter for packaging costs
    @packaging_category_filter = params[:packaging_category].presence

    # Sort parameter for packaging costs (whitelist column; default asc/desc)
    allowed_sort_columns = %w[expense_date amount category]
    @packaging_sort = allowed_sort_columns.include?(params[:packaging_sort]) ? params[:packaging_sort] : 'expense_date'
    @packaging_direction = %w[asc desc].include?(params[:packaging_direction]) ? params[:packaging_direction] : 'desc'

    # Group costs by main category
    @cookie_costs = @costs.cookie_costs.order(:order_date, :product_type)
    
    # Apply filtering and sorting to packaging costs (reorder replaces .recent so sort works)
    @packaging_costs = @costs.packaging_costs
    @packaging_costs = @packaging_costs.where(category: @packaging_category_filter) if @packaging_category_filter.present?
    @packaging_costs = @packaging_costs.reorder("#{@packaging_sort} #{@packaging_direction}")
    
    @marketing_costs = @costs.marketing_costs.order(:expense_date)

    # Calculate totals by main category
    @cookie_total = @cookie_costs.sum(:amount)
    @packaging_total = @packaging_costs.sum(:amount)
    @marketing_total = @marketing_costs.sum(:amount)
    @total_amount = @cookie_total + @packaging_total + @marketing_total

    # Calculate totals by subcategory for packaging (remove order clause for grouping)
    @packaging_by_category = @packaging_costs.reorder(nil).group(:category).sum(:amount).transform_keys do |key|
      Cost.category_mapping[key]
    end
    
    # Group packaging costs by category for display
    @packaging_costs_by_category = @packaging_costs.group_by(&:category)

    # All time totals
    all_costs = Cost.all
    @all_cookie_total = all_costs.cookie_costs.sum(:amount)
    @all_packaging_total = all_costs.packaging_costs.sum(:amount)
    @all_marketing_total = all_costs.marketing_costs.sum(:amount)
    @all_total_amount = @all_cookie_total + @all_packaging_total + @all_marketing_total

    # All time packaging breakdown (remove order clause for grouping)
    @all_packaging_by_category = all_costs.packaging_costs.reorder(nil).group(:category).sum(:amount).transform_keys do |key|
      Cost.category_mapping[key]
    end
  end
  
  def show
    # @cost is set by before_action
  end
  
  def new
    @cost = Cost.new
    @cost.expense_date = Date.today
    
    # Pre-select category based on parameter
    if params[:category].present?
      case params[:category]
      when 'cookie'
        @cost.category = 'cookie_cost'
        @preselected_category = 'cookie'
      when 'packaging'
        @preselected_category = 'packaging'
      when 'marketing'
        @cost.category = 'marketing_cost'
        @preselected_category = 'marketing'
      end
    end
  end
  
  def create
    @cost = Cost.new(cost_params)
    
    if @cost.save
      redirect_to admin_costs_path, notice: 'Cost recorded successfully! 💰'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
    # @cost is set by before_action
  end
  
  def update
    if @cost.update(cost_params)
      redirect_to admin_costs_path, notice: 'Cost updated successfully! ✅'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @cost.destroy
    redirect_to admin_costs_path, notice: 'Cost deleted successfully! 🗑️', status: :see_other
  end
  
  private
  
  def set_cost
    @cost = Cost.find(params[:id])
  end
  
  def cost_params
    params.require(:cost).permit(:category, :amount, :description, :expense_date, 
                                 :order_date, :amount_kg, :receive_date, :amount_to_pack, :product_type)
  end
end
