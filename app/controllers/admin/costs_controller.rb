class Admin::CostsController < ApplicationController
  include Filterable

  before_action :set_cost, only: [:show, :edit, :update, :destroy]

  def index
    # Date range filtering (default to last 30 days)
    @start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : 30.days.ago.to_date
    @end_date = params[:end_date].present? ? Date.parse(params[:end_date]) : Date.today

    # Filter costs by date range
    @costs = Cost.by_date_range(@start_date, @end_date).recent

    # Calculate summary by category
    @category_totals = Cost.category_totals(start_date: @start_date, end_date: @end_date)
    @total_amount = Cost.total_amount(start_date: @start_date, end_date: @end_date)

    # Get all costs for total summary (not filtered by date)
    @all_category_totals = Cost.category_totals
    @all_total_amount = Cost.total_amount
  end
  
  def show
    # @cost is set by before_action
  end
  
  def new
    @cost = Cost.new
    @cost.expense_date = Date.today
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
    params.require(:cost).permit(:category, :amount, :description, :expense_date)
  end
end
