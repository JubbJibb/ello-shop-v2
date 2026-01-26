# File Structure - Naming Consistency

## ✅ Controllers (All Match Routes)

| Controller File | Class Name | Route | Status |
|----------------|------------|-------|--------|
| `dashboard_controller.rb` | `Admin::DashboardController` | `admin/dashboard` | ✅ Match |
| `margin_controller.rb` | `Admin::MarginController` | `admin/margin` | ✅ Match |
| `setting_controller.rb` | `Admin::SettingController` | `admin/setting` | ✅ Match |
| `orders_controller.rb` | `Admin::OrdersController` | `admin/orders` | ✅ Match |
| `costs_controller.rb` | `Admin::CostsController` | `admin/costs` | ✅ Match |
| `downloads_controller.rb` | `Admin::DownloadsController` | `admin/downloads/*` | ✅ Match |

## ✅ Views (All Match Controllers)

| View Directory | Controller | Status |
|----------------|------------|--------|
| `dashboard/` | `DashboardController` | ✅ Match |
| `margin/` | `MarginController` | ✅ Match |
| `setting/` | `SettingController` | ✅ Match |
| `orders/` | `OrdersController` | ✅ Match |
| `costs/` | `CostsController` | ✅ Match |
| `downloads/` | `DownloadsController` | ✅ Match |

## ✅ JavaScript Controllers

| File | Data Attribute | Function | Status |
|------|----------------|----------|--------|
| `status_dropdown_controller.js` | `data-controller="status-dropdown"` | Order status dropdown | ✅ Match |
| `hello_controller.js` | N/A | ❌ Removed (unused example) | ✅ Cleaned |

## ✅ Models

| Model File | Table | Used | Status |
|------------|-------|------|--------|
| `order.rb` | `orders` | ✅ Yes | ✅ Active |
| `cost.rb` | `costs` | ✅ Yes | ✅ Active |
| `setting.rb` | `settings` | ✅ Yes | ✅ Active |
| `order_item.rb` | `order_items` | ⚠️ No | Legacy (see models/README.md) |
| `product.rb` | `products` | ⚠️ No | Legacy (see models/README.md) |
| `tracking_history.rb` | `tracking_histories` | ⚠️ No | Legacy (see models/README.md) |

## ✅ Helpers

| Helper File | Purpose | Status |
|-------------|---------|--------|
| `application_helper.rb` | General helpers | ✅ Active |
| `orders_helper.rb` | Order-specific helpers | ✅ Active |

## ✅ Services

| Service File | Purpose | Status |
|--------------|---------|--------|
| `order_filter_service.rb` | Order filtering/sorting/pagination | ✅ Active |
| `revenue_calculator.rb` | Revenue calculations | ✅ Active |
| `timeline_builder.rb` | Dashboard timeline data | ✅ Active |

## ✅ Concerns

| Concern File | Purpose | Status |
|--------------|---------|--------|
| `filterable.rb` | Date range filtering | ✅ Active |
| `sortable.rb` | Sorting logic | ✅ Active |
| `paginated.rb` | Pagination logic | ✅ Active |

## Summary

All active files are now properly named and match their functions:
- ✅ Controllers match routes
- ✅ Views match controllers
- ✅ JavaScript controllers match their data attributes
- ✅ Helpers organized by resource
- ✅ Services follow naming conventions
- ✅ Concerns follow naming conventions
- ✅ Unused example file removed
- ✅ Legacy models documented
