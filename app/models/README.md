# Models Documentation

## Active Models (Currently Used)

### Order
- **File:** `order.rb`
- **Table:** `orders`
- **Purpose:** Main order management with direct product fields (pork/chicken quantities and prices)
- **Status:** ✅ Active

### Cost
- **File:** `cost.rb`
- **Table:** `costs`
- **Purpose:** Expense tracking by category
- **Status:** ✅ Active

### Setting
- **File:** `setting.rb`
- **Table:** `settings`
- **Purpose:** Singleton configuration for default prices
- **Status:** ✅ Active

## Legacy Models (Not Currently Used)

These models exist in the database but are not used in the current application implementation.
The Order model uses direct fields instead of associations.

### OrderItem
- **File:** `order_item.rb`
- **Table:** `order_items`
- **Status:** ⚠️ Legacy - Not used in current implementation
- **Note:** Orders now use direct `pork_quantity`, `chicken_quantity` fields instead

### Product
- **File:** `product.rb`
- **Table:** `products`
- **Status:** ⚠️ Legacy - Not used in current implementation
- **Note:** Products are now hardcoded as Pork and Chicken in Order model

### TrackingHistory
- **File:** `tracking_history.rb`
- **Table:** `tracking_histories`
- **Status:** ⚠️ Legacy - Not used in current implementation
- **Note:** Order status is tracked directly in Order model via enum

## Migration Notes

If you want to clean up the database:
1. Create migrations to drop unused tables
2. Remove unused model files
3. Update schema accordingly
