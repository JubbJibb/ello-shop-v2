class Admin::OrdersController < ApplicationController
  include Filterable
  include Sortable
  include Paginated

  before_action :set_order, only: [:show, :edit, :update, :destroy]

  def index
    parse_date_range
    @status_filter = params[:status].presence
    parse_sort_params(
      default_column: 'created_at',
      default_direction: 'desc',
      valid_columns: ['order_number', 'created_at', 'delivery_date', 'customer_name', 'total_cost', 'status']
    )

    # Build filtered and sorted query
    @orders_query = Order.all
    @orders_query = apply_date_filter(@orders_query)
    @orders_query = apply_status_filter(@orders_query)
    @orders_query = apply_sorting(@orders_query)

    # Paginate results
    @orders = paginate_records(@orders_query, per_page: 10)
    @total_orders = @total_records
    @total_pages = @total_pages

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
      redirect_params = build_redirect_params
      redirect_to admin_orders_path(redirect_params), notice: "Order status updated to #{new_status.humanize}! ✅"
    else
      redirect_to admin_orders_path, alert: 'Failed to update order status.'
    end
  end

  def bulk_update_status
    order_ids = params[:order_ids] || []
    new_status = params[:status]

    if order_ids.empty?
      redirect_params = build_redirect_params
      redirect_to admin_orders_path(redirect_params), alert: 'Please select at least one order.'
      return
    end

    if new_status.blank? || !Order.statuses.keys.include?(new_status)
      redirect_params = build_redirect_params
      redirect_to admin_orders_path(redirect_params), alert: 'Please select a valid status.'
      return
    end

    orders = Order.where(id: order_ids)
    updated_count = orders.update_all(status: Order.statuses[new_status])

    if updated_count > 0
      redirect_params = build_redirect_params
      redirect_to admin_orders_path(redirect_params), notice: "Successfully updated #{updated_count} #{'order'.pluralize(updated_count)} to #{new_status.humanize}! ✅"
    else
      redirect_params = build_redirect_params
      redirect_to admin_orders_path(redirect_params), alert: 'Failed to update orders.'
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

  def apply_status_filter(scope)
    return scope unless @status_filter.present? && Order.statuses.keys.include?(@status_filter)
    scope.where(status: @status_filter)
  end

  def build_redirect_params
    redirect_params = {}
    redirect_params[:start_date] = params[:start_date] if params[:start_date].present?
    redirect_params[:end_date] = params[:end_date] if params[:end_date].present?
    redirect_params[:status] = params[:status_filter] if params[:status_filter].present?
    redirect_params[:page] = params[:page] if params[:page].present?
    redirect_params[:sort_by] = params[:sort_by] if params[:sort_by].present?
    redirect_params[:sort_direction] = params[:sort_direction] if params[:sort_direction].present?
    redirect_params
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
  