module ApplicationHelper
  def format_currency(amount)
    # Format number with thousand separators
    amount.to_f.round(2).to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
  end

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
end
