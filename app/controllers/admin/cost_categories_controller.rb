class Admin::CostCategoriesController < ApplicationController
  before_action :set_cost_category, only: [:show, :edit, :update, :destroy]

  def index
    @cost_categories = CostCategory.all.order(:category_type, :position, :display_name)
    @categories_by_type = @cost_categories.group_by(&:category_type)
  end

  def show
  end

  def new
    @cost_category = CostCategory.new
    @cost_category.active = true
    @cost_category.position = 0
  end

  def create
    @cost_category = CostCategory.new(cost_category_params)

    if @cost_category.save
      redirect_to admin_setting_path(anchor: 'categories'), notice: 'Cost category created successfully! ✅'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @cost_category.update(cost_category_params)
      redirect_to admin_setting_path(anchor: 'categories'), notice: 'Cost category updated successfully! ✅'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # Check if category is being used
    if Cost.where(category: @cost_category.name).any?
      redirect_to admin_setting_path(anchor: 'categories'), alert: "Cannot delete category '#{@cost_category.display_name}' because it is being used by existing cost entries."
    else
      @cost_category.destroy
      redirect_to admin_setting_path(anchor: 'categories'), notice: 'Cost category deleted successfully! 🗑️'
    end
  end

  private

  def set_cost_category
    @cost_category = CostCategory.find(params[:id])
  end

  def cost_category_params
    params.require(:cost_category).permit(
      :name,
      :category_type,
      :display_name,
      :description,
      :active,
      :position,
      :requires_product_type,
      :requires_order_date,
      :requires_amount_kg,
      :requires_receive_date,
      :requires_amount_to_pack
    )
  end
end
