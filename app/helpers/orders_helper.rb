module OrdersHelper
  def sortable_column(column, label, filter_params, current_sort, current_direction, alignment = 'left')
    new_direction = (current_sort == column && current_direction == 'asc') ? 'desc' : 'asc'
    sort_params = filter_params.merge(sort_by: column, sort_direction: new_direction)
    
    is_current = current_sort == column
    icon_class = if is_current
      current_direction == 'asc' ? 'rotate-180' : ''
    else
      'opacity-30'
    end
    
    content_tag :th, 
      scope: :col, 
      class: "px-3 py-4 text-#{alignment} text-xs font-semibold text-[#365314] uppercase tracking-wider cursor-pointer hover:bg-[#f5ae69]/30 transition-colors duration-200 select-none" do
      link_to admin_orders_path(sort_params), 
        class: "flex items-center gap-1 group",
        style: "justify-content: #{alignment == 'right' ? 'flex-end' : alignment == 'center' ? 'center' : 'flex-start'};" do
        content_tag(:span, label) +
        content_tag(:svg, 
          class: "w-4 h-4 transition-transform duration-200 #{icon_class}",
          fill: "none", 
          stroke: "currentColor", 
          viewBox: "0 0 24 24") do
          content_tag(:path, "", 
            stroke_linecap: "round", 
            stroke_linejoin: "round", 
            stroke_width: "2", 
            d: "M5 15l7-7 7 7")
        end
      end
    end
  end

  def order_status_badge(status)
    case status
    when 'pending'
      { bg: 'bg-yellow-100', text: 'text-yellow-700', border: 'border-yellow-200', dot: 'bg-yellow-700' }
    when 'preparing'
      { bg: 'bg-sky-100', text: 'text-sky-700', border: 'border-sky-200', dot: 'bg-sky-700' }
    when 'ready'
      { bg: 'bg-orange-200', text: 'text-orange-500', border: 'border-orange-300', dot: 'bg-orange-500' }
    when 'delivered'
      { bg: 'bg-emerald-100', text: 'text-emerald-700', border: 'border-emerald-200', dot: 'bg-emerald-700' }
    when 'cancelled'
      { bg: 'bg-gray-100', text: 'text-gray-700', border: 'border-gray-200', dot: 'bg-gray-700' }
    else
      { bg: 'bg-gray-100', text: 'text-gray-700', border: 'border-gray-200', dot: 'bg-gray-700' }
    end
  end

  def build_filter_params(start_date, end_date, status_filter, page, sort_by, sort_direction)
    params = {}
    params[:start_date] = start_date&.strftime('%Y-%m-%d') if start_date
    params[:end_date] = end_date&.strftime('%Y-%m-%d') if end_date
    params[:status] = status_filter if status_filter.present?
    params[:page] = page if page > 1
    params[:sort_by] = sort_by if sort_by.present?
    params[:sort_direction] = sort_direction if sort_direction.present?
    params
  end
end
