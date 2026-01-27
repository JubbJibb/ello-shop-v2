# Cost Categories Management Guide

## Overview

The cost category system has been made flexible to allow adding new categories in the future without code changes. The system supports both:

1. **Database-driven categories** (via `CostCategory` model) - Recommended for flexibility
2. **Enum-based categories** (hardcoded in `Cost` model) - Fallback for backward compatibility

## How It Works

### Database-Driven Categories (Flexible)

When the `cost_categories` table exists and contains categories, the system automatically:
- Loads categories from the database
- Displays them in forms and views dynamically
- Validates against database categories
- Includes them in all calculations and reports

### Enum-Based Categories (Fallback)

If the `cost_categories` table doesn't exist or is empty, the system falls back to:
- Hardcoded enum values in the `Cost` model
- Static category lists in views
- Enum-based validation

## Adding New Categories

### Method 1: Via Admin Interface (Recommended)

1. Navigate to **Admin → Categories** in the sidebar
2. Click **"Add New Category"**
3. Fill in the form:
   - **Category Name (Internal)**: Lowercase, underscore-separated (e.g., `ribbon_cost`)
   - **Display Name**: User-friendly name (e.g., `Ribbon Cost`)
   - **Main Category Type**: Choose Cookie, Packaging & Others, or Marketing
   - **Position**: Display order (lower numbers appear first)
   - **Description**: Optional description
   - **Required Fields**: For cookie-type categories, select which fields are required
   - **Active**: Check to make category available
4. Click **"Create Category"**

### Method 2: Via Rails Console

```ruby
# Add a new packaging category
CostCategory.create!(
  name: 'ribbon_cost',
  category_type: 'packaging',
  display_name: 'Ribbon Cost',
  description: 'Ribbon cost (ค่า ribbon)',
  active: true,
  position: 8,
  requires_product_type: false,
  requires_order_date: false,
  requires_amount_kg: false,
  requires_receive_date: false,
  requires_amount_to_pack: false
)
```

### Method 3: Via Seed File

Edit `db/seeds/cost_categories.rb` and add your new category, then run:

```bash
rails runner db/seeds/cost_categories.rb
```

## Category Types

### 1. Cookie Cost (`cookie`)
- Requires product type (pork/chicken)
- Requires order date, amount (kg), receive date, amount to pack
- Used for production costs

### 2. Packaging & Others (`packaging`)
- Simple cost entry (amount, expense date, description)
- Examples: Bag, Box, Bubble Wrap, Tape, Moisture Bag, Free Gift, Sticker Label
- Can add unlimited subcategories

### 3. Marketing (`marketing`)
- Simple cost entry
- Used for marketing expenses

## Category Fields

Each category can have:
- **name**: Internal identifier (must be unique, lowercase, underscore-separated)
- **category_type**: `cookie`, `packaging`, or `marketing`
- **display_name**: Name shown to users
- **description**: Optional description
- **active**: Whether category is available for use
- **position**: Display order
- **requires_product_type**: For cookie costs
- **requires_order_date**: For cookie costs
- **requires_amount_kg**: For cookie costs
- **requires_receive_date**: For cookie costs
- **requires_amount_to_pack**: For cookie costs

## Managing Categories

### View All Categories
- Navigate to **Admin → Categories**
- Categories are grouped by type (Cookie, Packaging, Marketing)

### Edit Category
- Click the edit icon next to any category
- Note: Category name and type cannot be changed after creation

### Delete Category
- Click the delete icon next to any category
- **Warning**: Categories cannot be deleted if they have associated cost entries

### Deactivate Category
- Edit the category and uncheck "Active"
- Deactivated categories won't appear in forms but existing costs remain

## Migration from Enum to Database

To migrate from enum-based to database-driven categories:

1. Run the migration:
   ```bash
   rails db:migrate
   ```

2. Seed initial categories:
   ```bash
   rails runner db/seeds/cost_categories.rb
   ```

3. The system will automatically use database categories once they exist

## Benefits

✅ **No Code Changes**: Add new categories through the UI  
✅ **Flexible**: Unlimited categories per type  
✅ **Backward Compatible**: Works with existing enum-based system  
✅ **Dynamic**: Views and forms automatically update  
✅ **Safe**: Can't delete categories in use  
✅ **Organized**: Categories grouped by type with ordering

## Example: Adding "Ribbon Cost"

1. Go to **Admin → Categories**
2. Click **"Add New Category"**
3. Fill in:
   - Name: `ribbon_cost`
   - Display Name: `Ribbon Cost`
   - Type: `Packaging & Others`
   - Position: `8`
   - Description: `Ribbon cost (ค่า ribbon)`
   - Active: ✓
4. Click **"Create Category"**

The new category will immediately:
- Appear in the cost entry form under "Packaging & Others"
- Be included in packaging totals
- Be allocated in margin calculations
- Appear in dashboard and costs index pages
