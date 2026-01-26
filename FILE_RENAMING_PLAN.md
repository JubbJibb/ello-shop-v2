# File Renaming Plan

## Current Status Analysis

### Controllers ✓ (Already Consistent)
- `dashboard_controller.rb` → matches route `dashboard`
- `margin_controller.rb` → matches route `margin`
- `setting_controller.rb` → matches route `setting`
- `orders_controller.rb` → matches route `orders`
- `costs_controller.rb` → matches route `costs`
- `downloads_controller.rb` → matches route `downloads`

### Views ✓ (Already Consistent)
- `dashboard/` → matches `DashboardController`
- `margin/` → matches `MarginController`
- `setting/` → matches `SettingController`
- `orders/` → matches `OrdersController`
- `costs/` → matches `CostsController`
- `downloads/` → matches `DownloadsController`

### JavaScript Controllers
- `status_dropdown_controller.js` → Used for order status dropdown (✓ good name)
- `hello_controller.js` → Default example file (should be removed or renamed)

### Models
- `order.rb` → Used (✓)
- `cost.rb` → Used (✓)
- `setting.rb` → Used (✓)
- `order_item.rb` → Not used in current implementation (legacy)
- `product.rb` → Not used in current implementation (legacy)
- `tracking_history.rb` → Not used in current implementation (legacy)

## Actions to Take

1. Remove or rename `hello_controller.js` (unused example)
2. Document unused models (order_item, product, tracking_history)
3. Verify all file names match their functions
