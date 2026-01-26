# Ellö Shop v2 🍪

A comprehensive Ruby on Rails web application for managing homemade dog cookie orders, tracking costs, and analyzing profit margins.

---

## 📋 Project Information

**Project Name:** Ellö Shop v2  
**Version:** 2.0  
**Description:** A full-featured order management system for a homemade dog cookie business. The application provides complete order tracking, cost management, profit/loss analysis, and administrative tools.

**Key Features:**
- 🛒 Complete order management system
- 💰 Cost tracking by category
- 📊 Profit & loss analysis with margin calculations
- 📈 Dashboard with timeline visualization
- ⚙️ Centralized settings management
- 📥 Excel export for orders and costs
- 🎨 Modern, responsive UI with custom branding

---

## 🏗️ Architecture

### MVC Architecture
The application follows the **Model-View-Controller (MVC)** pattern:

- **Models:** Business logic and data validation (`app/models/`)
  - `Order` - Order management with status tracking
  - `Cost` - Expense tracking by category
  - `Setting` - Singleton pattern for application-wide settings

- **Controllers:** Request handling and business logic (`app/controllers/admin/`)
  - `OrdersController` - CRUD operations for orders
  - `CostsController` - Cost entry management
  - `MarginsController` - Profit/loss calculations
  - `DashboardsController` - Analytics and timeline data
  - `SettingsController` - Default price configuration
  - `DownloadsController` - Excel export functionality

- **Views:** Presentation layer (`app/views/admin/`)
  - ERB templates with Tailwind CSS styling
  - Reusable partials for forms and components
  - Responsive layouts with sidebar navigation

### Application Structure
```
ello-shop-v2/
├── app/
│   ├── controllers/admin/     # Admin namespace controllers
│   ├── models/                # ActiveRecord models
│   ├── views/admin/           # View templates
│   ├── helpers/               # View helpers
│   └── assets/                # Stylesheets and images
├── config/                    # Application configuration
├── db/                        # Database migrations and schema
└── public/                    # Static assets
```

### Design Patterns
- **Singleton Pattern:** `Setting` model ensures single configuration record
- **RESTful Routes:** Standard Rails resource routing
- **Service Objects:** Business logic encapsulated in controllers
- **Partial Views:** Reusable UI components

---

## 💻 Technology Stack

### Backend
| Technology | Version | Purpose |
|------------|---------|---------|
| **Ruby** | 3.3+ | Programming Language |
| **Rails** | 8.1.2 | Web Framework |
| **PostgreSQL** | 14+ | Relational Database |
| **Puma** | >= 5.0 | Web Server |

### Frontend
| Technology | Version | Purpose |
|------------|---------|---------|
| **Tailwind CSS** | 3.x | Utility-first CSS Framework |
| **Stimulus** | 3.x | JavaScript Framework (Hotwire) |
| **Turbo** | 8.x | SPA-like Page Navigation |
| **Chart.js** | 4.4.0 | Data Visualization |

### Development Tools
| Technology | Purpose |
|------------|---------|
| **Propshaft** | Asset Pipeline |
| **Importmap** | JavaScript Module Management |
| **Kamal** | Docker-based Deployment |
| **Solid Cache/Queue/Cable** | Database-backed adapters |

### Key Gems
- `pg` - PostgreSQL adapter
- `tailwindcss-rails` - Tailwind CSS integration
- `turbo-rails` - Hotwire Turbo integration
- `stimulus-rails` - Hotwire Stimulus integration
- `image_processing` - Image variant processing
- `caxlsx_rails` - Excel file generation and export

---

## 🗄️ Database

### Database System
- **Type:** PostgreSQL 14+
- **Adapter:** `pg` gem
- **Connection Pooling:** Configured via `database.yml`

### Database Schema

#### Orders Table
Stores order information with customer details and product quantities.

**Key Fields:**
- `order_number` (string, unique) - Auto-generated format: `ELYYYYMMDD-###`
- `customer_name`, `customer_address` - Customer information
- `pork_quantity`, `chicken_quantity` - Product quantities
- `pork_unit_price`, `chicken_unit_price` - Product prices
- `delivery_cost` - Delivery fee
- `total_cost` - Calculated total
- `status` (enum) - Order status: pending, preparing, ready, delivered, cancelled
- `delivery_channel` (enum) - home_delivery or pickup
- `order_date`, `delivery_date` - Date fields

#### Costs Table
Tracks expenses by category for cost analysis.

**Key Fields:**
- `category` (enum) - Cost category:
  - `production_cost` - Production Cost
  - `packaging_cost` - Packaging Cost
  - `bubble_wrap_cost` - ค่าบับเบิ้ล
  - `moisture_bag_cost` - ค่าซองกันชื้น
- `amount` (decimal) - Expense amount
- `description` (text) - Optional description
- `expense_date` (date) - Date of expense

#### Settings Table
Singleton configuration for default prices.

**Key Fields:**
- `pork_unit_price` (decimal) - Default pork price
- `chicken_unit_price` (decimal) - Default chicken price
- `default_delivery_cost` (decimal) - Default delivery fee

### Database Relationships
- Orders are independent entities
- Costs are independent expense records
- Settings uses singleton pattern (single record)

### Migrations
All migrations are located in `db/migrate/`:
- Order creation and modifications
- Cost tracking setup
- Settings configuration

---

## 🎨 Design

### Color Palette
The application uses a custom color scheme inspired by warm, earthy tones:

**Primary Colors:**
- `#d5b899` - Main primary color (light brown)
- `#bf9a73` - Darker primary (medium brown)
- `#523519` - Dark brown (titles, icons background)

**Accent Colors:**
- `#ecfccb` - Lime-100 (Chicken product theme)
- `#365314` - Lime-900 (Chicken text)
- `#fecaca` - Red-200 (Pork product theme)
- `#b91c1c` - Red-700 (Pork text)
- `#f5ae69` - Hover effects
- `#faf0e6` - Background color

**Status Colors:**
- Yellow-100/Yellow-700 - Pending
- Sky-100/Sky-700 - Preparing
- Orange-200/Orange-500 - Ready
- Emerald-100/Emerald-700 - Delivered

### UI Components
- **Sidebar Navigation:** Fixed left sidebar with menu items
- **Banner Image:** Customizable banner at top of pages
- **Cards:** Gradient backgrounds with rounded corners
- **Tables:** Responsive tables with hover effects
- **Forms:** Styled inputs with focus states
- **Buttons:** Custom color `#7d634a` with hover effects
- **Icons:** SVG icons with consistent styling

### Typography
- **Font:** Comfortaa (Google Fonts)
- **Headings:** Bold, dark brown (`#523519`)
- **Body Text:** Various shades of brown and green

### Responsive Design
- Mobile-first approach
- Breakpoints: sm, md, lg
- Collapsible sidebar on mobile
- Responsive tables with horizontal scroll

### Design Features
- Real-time calculations with visual feedback
- Animated notifications
- Smooth transitions and hover effects
- Consistent spacing and padding
- Custom gradients and shadows

---

## 🚀 Installation

### Prerequisites

Before you begin, ensure you have the following installed:

- **Ruby** 3.3 or higher
- **Rails** 8.1.2
- **PostgreSQL** 14 or higher
- **Node.js** (for asset compilation)
- **Bundler** gem
- **Git**

### Step-by-Step Installation

#### 1. Clone the Repository

```bash
git clone https://github.com/JubJubJib/ello-shop-v2.git
cd ello-shop-v2
```

#### 2. Install Ruby Dependencies

```bash
bundle install
```

**Note:** This will install all required gems including `caxlsx_rails` for Excel export functionality.

#### 3. Setup Database

Create and configure the PostgreSQL database:

```bash
# Create database
rails db:create

# Run migrations
rails db:migrate

# (Optional) Seed initial data
rails db:seed
```

**Note:** Make sure PostgreSQL is running and accessible. Update `config/database.yml` if needed.

#### 4. Initialize Settings

Create the initial settings record:

```bash
rails runner "Setting.instance"
```

This creates the singleton settings record with default values.

#### 5. Install JavaScript Dependencies

```bash
# Install npm packages (if needed)
npm install
```

#### 6. Precompile Assets (Optional)

For production-like environment:

```bash
rails assets:precompile
```

#### 7. Start the Server

```bash
# Development server
rails server

# Or use the dev script
bin/dev
```

#### 8. Access the Application

Open your browser and navigate to:
- **Development:** [http://localhost:3000](http://localhost:3000)
- **Default Route:** Redirects to `/admin/dashboard`

### Environment Setup

#### Database Configuration

Edit `config/database.yml` if you need custom database settings:

```yaml
development:
  database: ello_shop_v2_development
  username: your_username  # Optional
  password: your_password  # Optional
  host: localhost          # Optional
  port: 5432              # Optional
```

#### Environment Variables

For production, set these environment variables:

```bash
ELLO_SHOP_V2_DATABASE_PASSWORD=your_password
RAILS_MAX_THREADS=5
```

### Troubleshooting

#### Database Connection Issues

If you encounter database connection errors:

1. Ensure PostgreSQL is running:
   ```bash
   # macOS
   brew services start postgresql
   
   # Linux
   sudo systemctl start postgresql
   ```

2. Create a PostgreSQL user if needed:
   ```bash
   createuser -s your_username
   ```

3. Verify database exists:
   ```bash
   rails db:version
   ```

#### Asset Compilation Issues

If assets don't load:

```bash
# Clear assets
rails assets:clobber

# Recompile
rails assets:precompile
```

#### Migration Issues

If migrations fail:

```bash
# Check migration status
rails db:migrate:status

# Rollback if needed
rails db:rollback

# Run migrations again
rails db:migrate
```

---

## 📊 Core Features

### Order Management
- ✅ Create, read, update, delete orders
- ✅ Auto-generated order numbers (format: `ELYYYYMMDD-###`)
- ✅ Status tracking workflow
- ✅ Real-time total calculation
- ✅ Date and status filtering
- ✅ Pagination (10 orders per page)
- ✅ Excel export with formatted data

### Cost Tracking
- ✅ Record expenses by category
- ✅ Category summaries
- ✅ Date range filtering
- ✅ All-time and period totals
- ✅ Excel export with category breakdown

### Profit & Loss Analysis
- ✅ Revenue calculation by product type
- ✅ Cost breakdown by category
- ✅ Margin percentage calculations
- ✅ Product-specific profit analysis
- ✅ Overall summary

### Dashboard
- ✅ Order status timeline graph
- ✅ Statistics cards
- ✅ Date range filtering
- ✅ Chart.js visualization

### Settings
- ✅ Default price configuration
- ✅ Singleton pattern implementation
- ✅ Pre-fill prices in new orders

### Data Export
- ✅ Excel export for orders (all order details with summary)
- ✅ Excel export for costs (with category breakdown)
- ✅ Formatted Excel files with custom styling
- ✅ Download links in sidebar navigation

---

## 🗺️ Routes

### Admin Routes

```
/admin/dashboard          # Dashboard with timeline
/admin/orders             # Orders listing (index)
/admin/orders/new         # Create new order
/admin/orders/:id         # View order details
/admin/orders/:id/edit    # Edit order
/admin/costs              # Cost entries listing
/admin/costs/new          # Create cost entry
/admin/costs/:id          # View cost details
/admin/costs/:id/edit     # Edit cost entry
/admin/margin             # Profit & loss analysis
/admin/setting            # View settings
/admin/setting/edit       # Edit settings
/admin/downloads/orders   # Export orders to Excel
/admin/downloads/costs   # Export costs to Excel
```

### Root Route
```
/ → /admin/dashboard
```

---

## 📝 Additional Notes

### Background Image
Place `background.jpg` in `public/` or `app/assets/images/` for custom background.

### Banner Image
Place `NewBanner.png` in `app/assets/images/` for the header banner.

### Excel Export Configuration

The application uses `caxlsx_rails` for Excel file generation. The MIME type for `.xlsx` is automatically registered via `config/initializers/mime_types.rb` and `config/initializers/caxlsx.rb`.

**Export Features:**
- Orders export includes: order details, customer info, quantities, prices, totals, status, and delivery channel
- Costs export includes: expense date, category, amount, description, and category summary
- Both exports include formatted headers, custom styling, and summary rows

**Accessing Exports:**
- Navigate to the sidebar and click "Downloads" section
- Click "Orders" to download all orders as Excel
- Click "Costs" to download all costs as Excel

### Customization
- Colors can be adjusted in `app/assets/stylesheets/application.tailwind.css`
- Layout components in `app/views/layouts/`
- Form partials in respective view directories
- Excel export templates in `app/controllers/admin/downloads_controller.rb`

---

## 📄 License

[Add your license information here]

---

## 👥 Contributors

[Add contributor information here]

---

**Built with ❤️ using Ruby on Rails**
