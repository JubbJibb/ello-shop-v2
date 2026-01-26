class OrderFilterService
  attr_reader :orders, :filters, :sort_params, :pagination_params

  def initialize(orders: Order.all, filters: {}, sort_params: {}, pagination_params: {})
    @orders = orders
    @filters = filters
    @sort_params = sort_params
    @pagination_params = pagination_params
  end

  def call
    result = orders
    result = apply_filters(result)
    result = apply_sorting(result)
    paginated_result = apply_pagination(result)
    
    {
      records: paginated_result,
      total_count: result.count,
      pagination: pagination_metadata(result.count)
    }
  end

  private

  def apply_filters(scope)
    scope = apply_date_filter(scope) if filters[:start_date] || filters[:end_date]
    scope = apply_status_filter(scope) if filters[:status].present?
    scope
  end

  def apply_date_filter(scope)
    start_date = filters[:start_date]
    end_date = filters[:end_date]

    if start_date && end_date
      scope.where(created_at: start_date.beginning_of_day..end_date.end_of_day)
    elsif start_date
      scope.where('created_at >= ?', start_date.beginning_of_day)
    elsif end_date
      scope.where('created_at <= ?', end_date.end_of_day)
    else
      scope
    end
  end

  def apply_status_filter(scope)
    return scope unless filters[:status].present? && Order.statuses.keys.include?(filters[:status])
    scope.where(status: filters[:status])
  end

  def apply_sorting(scope)
    sort_by = sort_params[:column] || 'created_at'
    sort_direction = sort_params[:direction] || 'desc'
    
    valid_columns = ['order_number', 'created_at', 'delivery_date', 'customer_name', 'total_cost', 'status']
    sort_by = 'created_at' unless valid_columns.include?(sort_by)
    sort_direction = 'desc' unless ['asc', 'desc'].include?(sort_direction)
    
    scope.order("#{sort_by} #{sort_direction}")
  end

  def apply_pagination(scope)
    per_page = pagination_params[:per_page] || 10
    page = pagination_params[:page]&.to_i || 1
    page = 1 if page < 1
    
    offset = (page - 1) * per_page
    scope.limit(per_page).offset(offset)
  end

  def pagination_metadata(total_count)
    per_page = pagination_params[:per_page] || 10
    page = pagination_params[:page]&.to_i || 1
    total_pages = total_count > 0 ? (total_count.to_f / per_page).ceil : 1
    
    {
      page: page,
      per_page: per_page,
      total_pages: total_pages,
      total_count: total_count
    }
  end
end
