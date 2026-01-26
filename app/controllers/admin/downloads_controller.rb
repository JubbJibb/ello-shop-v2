class Admin::DownloadsController < ApplicationController
  # Ensure MIME type is registered
  before_action :register_xlsx_mime_type
  
  def orders
    @orders = Order.all.order(created_at: :desc)
    
    respond_to do |format|
      format.xlsx {
        ensure_axlsx_loaded
        
        response.headers['Content-Disposition'] = "attachment; filename=\"orders_#{Date.today.strftime('%Y%m%d')}.xlsx\""
        response.headers['Content-Type'] = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
        
        package = Axlsx::Package.new
        workbook = package.workbook
        
        workbook.styles do |s|
          header_style = s.add_style(
            bg_color: "D5B899",
            fg_color: "FFFFFF",
            b: true,
            alignment: { horizontal: :center, vertical: :center },
            border: { style: :thin, color: "000000" }
          )
          
          title_style = s.add_style(
            bg_color: "523519",
            fg_color: "FAF0E6",
            b: true,
            sz: 14,
            alignment: { horizontal: :center, vertical: :center }
          )
          
          cell_style = s.add_style(
            alignment: { horizontal: :left, vertical: :center },
            border: { style: :thin, color: "CCCCCC" }
          )

          workbook.add_worksheet(name: "Orders") do |sheet|
            # Title Row
            sheet.add_row ["Ellö Shop - Orders Export"], style: title_style
            sheet.add_row ["Generated: #{Time.current.strftime('%B %d, %Y at %I:%M %p')}"], style: cell_style
            sheet.add_row [] # Empty row
            
            # Headers
            headers = [
              "Order #", "Order Date", "Delivery Date", "Customer Name", 
              "Customer Address", "Pork Qty", "Pork Price", "Chicken Qty", 
              "Chicken Price", "Delivery Cost", "Total Cost", "Status", "Delivery Channel"
            ]
            sheet.add_row headers, style: header_style
            
            # Data Rows
            @orders.each do |order|
              sheet.add_row [
                order.order_number,
                order.order_date&.strftime('%Y-%m-%d'),
                order.delivery_date&.strftime('%Y-%m-%d'),
                order.customer_name,
                order.customer_address,
                order.pork_quantity || 0,
                order.pork_unit_price || 0,
                order.chicken_quantity || 0,
                order.chicken_unit_price || 0,
                order.delivery_cost || 0,
                order.total_cost || 0,
                order.status&.humanize,
                order.delivery_channel&.humanize
              ], style: cell_style
            end
            
            # Summary Row
            sheet.add_row []
            sheet.add_row ["Total Orders: #{@orders.count}", nil, nil, nil, nil, nil, nil, nil, nil, nil, "Total Revenue: ฿#{@orders.sum(:total_cost) || 0}"], style: header_style
            
            # Auto-size columns
            sheet.column_widths 15, 12, 12, 20, 30, 10, 12, 10, 12, 12, 12, 12, 15
          end
        end
        
        send_data package.to_stream.read, filename: "orders_#{Date.today.strftime('%Y%m%d')}.xlsx", type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      }
    end
  end
  
  def costs
    @costs = Cost.all.order(expense_date: :desc, created_at: :desc)
    
    respond_to do |format|
      format.xlsx {
        ensure_axlsx_loaded
        
        response.headers['Content-Disposition'] = "attachment; filename=\"costs_#{Date.today.strftime('%Y%m%d')}.xlsx\""
        response.headers['Content-Type'] = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
        
        package = Axlsx::Package.new
        workbook = package.workbook
        
        workbook.styles do |s|
          header_style = s.add_style(
            bg_color: "D5B899",
            fg_color: "FFFFFF",
            b: true,
            alignment: { horizontal: :center, vertical: :center },
            border: { style: :thin, color: "000000" }
          )
          
          title_style = s.add_style(
            bg_color: "523519",
            fg_color: "FAF0E6",
            b: true,
            sz: 14,
            alignment: { horizontal: :center, vertical: :center }
          )
          
          cell_style = s.add_style(
            alignment: { horizontal: :left, vertical: :center },
            border: { style: :thin, color: "CCCCCC" }
          )

          workbook.add_worksheet(name: "Costs") do |sheet|
            # Title Row
            sheet.add_row ["Ellö Shop - Costs Export"], style: title_style
            sheet.add_row ["Generated: #{Time.current.strftime('%B %d, %Y at %I:%M %p')}"], style: cell_style
            sheet.add_row [] # Empty row
            
            # Headers
            headers = ["Date", "Category", "Amount (฿)", "Description"]
            sheet.add_row headers, style: header_style
            
            # Data Rows
            @costs.each do |cost|
              sheet.add_row [
                cost.expense_date.strftime('%Y-%m-%d'),
                cost.category_display_name,
                cost.amount,
                cost.description || ''
              ], style: cell_style
            end
            
            # Summary Section
            sheet.add_row []
            sheet.add_row ["Summary by Category"], style: title_style
            
            category_totals = Cost.category_totals
            sheet.add_row ["Category", "Total Amount (฿)"], style: header_style
            
            category_totals.each do |category, total|
              sheet.add_row [category, total], style: cell_style
            end
            
            sheet.add_row ["Total All Costs", @costs.sum(:amount)], style: header_style
            
            # Auto-size columns
            sheet.column_widths 12, 25, 15, 40
          end
        end
        
        send_data package.to_stream.read, filename: "costs_#{Date.today.strftime('%Y%m%d')}.xlsx", type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      }
    end
  end
  
  private
  
  def ensure_axlsx_loaded
    unless defined?(Axlsx::Package)
      raise "Axlsx gem not loaded. Please restart your Rails server to load the caxlsx initializer."
    end
  end
  
  def register_xlsx_mime_type
    unless Mime::Type.lookup_by_extension(:xlsx)
      Mime::Type.register "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", :xlsx
    end
  end
end
