# Ellö Shop v2 🍪

A comprehensive Ruby on Rails web application for managing homemade dog cookie orders, tracking costs, and analyzing profit margins.

---

## 📋 Project Information

**Project Name:** Ellö Shop v2  
**Version:** 2.0  
**Description:** A full-featured order management system for a homemade dog cookie business. The application provides complete order tracking, cost management, profit/loss analysis, and administrative tools.

**Key Features:**
- 🛒 Complete order management system with interactive status updates
- 💰 Cost tracking by category with detailed breakdowns
- 📊 Profit & loss analysis with accurate margin calculations
- 📈 Interactive dashboard with timeline and status distribution charts
- ⚙️ Centralized settings management
- 📥 Excel export for orders and costs
- 🎨 Modern, responsive UI with custom branding
- 🔍 Advanced filtering, sorting, and pagination
- 📱 Clickable charts with detailed order views

---

## 🏗️ Architecture

### MVC Architecture
The application follows the **Model-View-Controller (MVC)** pattern:

- **Models:** Business logic and data validation (`app/models/`)
  - `Order` - Order management with status tracking
  - `Cost` - Expense tracking by category
  - `Setting` - Singleton pattern for application-wide settings

- **Controllers:** Request handling and business logic (`app/controllers/admin/`)
  - `OrdersController` - CRUD operations with filtering, sorting, and pagination
  - `CostsController` - Cost entry management
  - `MarginController` - Profit/loss calculations with cost allocation
  - `DashboardController` - Analytics, timeline data, and revenue metrics
  - `SettingController` - Default price configuration (singleton)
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
- **Service Objects:** Business logic encapsulated in service classes (`RevenueCalculator`, `TimelineBuilder`)
- **Concerns:** Reusable controller logic (`Filterable`, `Sortable`, `Paginated`)
- **Partial Views:** Reusable UI components

---

## 🔧 Technical Design

### System Architecture

The application follows a **layered architecture** with clear separation of concerns:

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                    │
│  (Views, JavaScript, Stimulus Controllers, Chart.js)    │
└─────────────────────────────────────────────────────────┘
                          ↕
┌─────────────────────────────────────────────────────────┐
│                    Controller Layer                     │
│  (Request Handling, Parameter Parsing, Response)       │
│  + Concerns (Filterable, Sortable, Paginated)           │
└─────────────────────────────────────────────────────────┘
                          ↕
┌─────────────────────────────────────────────────────────┐
│                    Service Layer                        │
│  (Business Logic: RevenueCalculator, TimelineBuilder)  │
└─────────────────────────────────────────────────────────┘
                          ↕
┌─────────────────────────────────────────────────────────┐
│                    Model Layer                          │
│  (ActiveRecord Models, Validations, Callbacks)          │
└─────────────────────────────────────────────────────────┘
                          ↕
┌─────────────────────────────────────────────────────────┐
│                    Database Layer                       │
│  (PostgreSQL - Data Persistence)                        │
└─────────────────────────────────────────────────────────┘
```

### Design Patterns Implementation

#### 1. Singleton Pattern
**Implementation:** `Setting` model
```ruby
def self.instance
  first_or_create! do |setting|
    setting.pork_unit_price = 60.0
    setting.chicken_unit_price = 60.0
    setting.default_delivery_cost = 0.0
  end
end
```
**Purpose:** Ensures only one settings record exists system-wide
**Usage:** Accessed via `Setting.instance` throughout the application

#### 2. Service Objects
**Purpose:** Encapsulate complex business logic outside of controllers/models

**RevenueCalculator Service:**
- Calculates revenue by product type (Pork, Chicken, Delivery)
- Provides aggregated revenue calculations
- Stateless, pure calculation methods

**TimelineBuilder Service:**
- Transforms order data into timeline format
- Groups orders by date
- Returns structured data for Chart.js visualization

**Benefits:**
- Testable in isolation
- Reusable across controllers
- Single Responsibility Principle

#### 3. Controller Concerns
**Purpose:** Extract reusable controller logic into modules

**Filterable Concern:**
- Date range parsing and validation
- Date filtering on ActiveRecord scopes
- Handles edge cases (invalid dates, nil values)

**Sortable Concern:**
- Parameter parsing for sort column and direction
- Validates sortable columns
- Applies sorting to ActiveRecord scopes

**Paginated Concern:**
- Handles pagination logic
- Calculates total pages and records
- Returns paginated results with metadata

**Benefits:**
- DRY (Don't Repeat Yourself)
- Consistent behavior across controllers
- Easy to test and maintain

#### 4. Callback Pattern
**Implementation:** ActiveRecord callbacks in models

**Order Model:**
- `before_create :generate_order_number` - Auto-generates unique order numbers
- `before_validation :set_defaults` - Sets default values from Settings
- `before_save :calculate_total` - Calculates total cost automatically

**Benefits:**
- Automatic data consistency
- Business rules enforced at model level
- Reduces controller complexity

### Data Flow

#### Order Creation Flow
```
1. User submits form → OrdersController#create
2. Controller validates parameters → order_params
3. Order.new(order_params) → Model instantiation
4. before_validation callback → set_defaults (from Settings)
5. Validations run → customer_name, dates, quantities
6. before_create callback → generate_order_number
7. before_save callback → calculate_total
8. order.save → Database insert
9. Redirect with success message
```

#### Dashboard Data Flow
```
1. User visits /admin/dashboard → DashboardController#index
2. Controller queries orders → Order.all
3. Filter by date range → where(order_date: start_date..end_date)
4. Service layer → TimelineBuilder.build(orders, start_date, end_date)
5. Service returns structured data → { date: count }
6. Controller calculates metrics → RevenueCalculator methods
7. View renders → ERB template with Chart.js initialization
8. JavaScript → Chart.js creates visualizations
9. User interaction → Click pie chart segment
10. JavaScript → Opens modal with filtered orders
```

#### Margin Calculation Flow
```
1. User selects date range → MarginController#index
2. Controller filters orders and costs by date
3. Revenue calculation → RevenueCalculator service methods
4. Cost allocation logic:
   - Calculate product revenue (Pork + Chicken, excluding Delivery)
   - Calculate revenue shares per product
   - Allocate all costs proportionally:
     * Production Cost × revenue_share
     * Packaging Cost × revenue_share
     * Bubble Wrap Cost × revenue_share
     * Moisture Bag Cost × revenue_share
5. Profit calculation → Revenue - Allocated Costs
6. Margin calculation → (Profit / Revenue) × 100
7. View displays → Formatted results with breakdowns
```

### Frontend Architecture

#### Component Structure
```
Layout (application.html.erb)
├── Sidebar (partial)
│   ├── Navigation links
│   └── Active state management
├── Main Content Area
│   ├── Banner Image
│   ├── Page Header
│   ├── Filter Forms (if applicable)
│   ├── Statistics Cards
│   ├── Data Tables
│   └── Charts (Chart.js)
└── Notifications (Flash messages)
```

#### JavaScript Architecture

**Stimulus Controllers:**
- `status_dropdown_controller.js` - Manages inline status update dropdowns
- Follows Stimulus conventions (targets, actions)
- Handles click events and menu visibility

**Chart.js Integration:**
- Timeline Chart - Line chart for orders over time
- Pie Chart - Status distribution with click handlers
- Initialization with Turbo/Hotwire support
- Event handlers for user interactions

**Chart Initialization Pattern:**
```javascript
1. Check DOM ready state
2. Verify Chart.js library loaded
3. Verify canvas element exists
4. Create chart instance
5. Store reference for cleanup
6. Register Turbo events for re-initialization
```

### API Design

#### RESTful Routes
All routes follow REST conventions:

**Resource Routes:**
- `GET /admin/orders` - Index (list with filters)
- `GET /admin/orders/new` - New form
- `POST /admin/orders` - Create
- `GET /admin/orders/:id` - Show
- `GET /admin/orders/:id/edit` - Edit form
- `PATCH /admin/orders/:id` - Update
- `DELETE /admin/orders/:id` - Destroy

**Member Routes:**
- `PATCH /admin/orders/:id/update_status` - Custom status update

**Collection Routes:**
- `GET /admin/downloads/orders` - Excel export
- `GET /admin/downloads/costs` - Excel export

#### Response Formats
- **HTML:** Standard ERB templates for UI
- **XLSX:** Excel files for data export
- **JSON:** Used internally for Chart.js data serialization

### Security Considerations

#### Input Validation
- **Model Level:** ActiveRecord validations on all models
- **Controller Level:** Strong parameters (`order_params`, `cost_params`)
- **View Level:** ERB auto-escaping for XSS prevention

#### Data Protection
- **SQL Injection:** Prevented by ActiveRecord parameterized queries
- **XSS Attacks:** ERB auto-escaping, sanitized user input
- **CSRF Protection:** Rails CSRF tokens on all forms
- **Mass Assignment:** Strong parameters prevent unauthorized attribute updates

#### Authentication & Authorization
- Currently: No authentication (assumes trusted environment)
- **Future Enhancement:** Can add Devise or similar gem

### Performance Optimizations

#### Database Queries
- **Eager Loading:** Uses `includes` where needed to prevent N+1 queries
- **Scopes:** Reusable query chains (`by_date_range`, `recent`)
- **Indexes:** Database indexes on frequently queried columns
- **Pagination:** Limits result sets (10 items per page)

#### Caching Strategy
- **Asset Caching:** Propshaft handles asset compilation and caching
- **Database-backed Cache:** Solid Cache adapter for Rails cache
- **View Caching:** Can be enabled for static content

#### Frontend Performance
- **Lazy Loading:** Chart.js loaded in `<head>` for early availability
- **Turbo Navigation:** SPA-like experience without full page reloads
- **Asset Optimization:** Tailwind CSS purged for production

### Error Handling

#### Model Validation Errors
- Displayed inline in forms
- User-friendly error messages
- Prevents invalid data persistence

#### Controller Error Handling
- **Date Parsing:** Graceful handling of invalid dates in `Filterable` concern
- **Record Not Found:** Standard Rails 404 handling
- **Parameter Errors:** Strong parameters prevent invalid input

#### JavaScript Error Handling
- **Chart Initialization:** Retry logic if Chart.js not loaded
- **Canvas Check:** Verifies element exists before rendering
- **Console Warnings:** Helpful debugging messages

### Data Integrity

#### Database Constraints
- **Unique Constraints:** `order_number` must be unique
- **Foreign Keys:** (Not applicable - independent models)
- **NOT NULL:** Required fields enforced at database level

#### Application-Level Integrity
- **Order Number Generation:** Ensures uniqueness via database query
- **Total Calculation:** Automatic via `before_save` callback
- **Settings Singleton:** Application ensures single record

### Scalability Considerations

#### Current Architecture
- **Stateless Controllers:** Each request is independent
- **Service Objects:** Stateless, can be easily cached
- **Database Queries:** Optimized with proper indexes

#### Horizontal Scaling Potential
- **Stateless Design:** Can run multiple app servers
- **Database Connection Pooling:** Configured for concurrent requests
- **Asset CDN:** Can offload static assets to CDN

#### Future Enhancements
- **Background Jobs:** For heavy calculations (Sidekiq, Solid Queue)
- **Caching Layer:** Redis for session and cache storage
- **Database Replication:** Read replicas for reporting queries

### Testing Strategy

#### Model Tests
- Validation tests
- Callback tests
- Scope tests
- Association tests (if applicable)

#### Controller Tests
- Action tests (index, show, create, update, destroy)
- Parameter filtering tests
- Redirect tests
- Flash message tests

#### Service Object Tests
- Calculation accuracy tests
- Edge case handling
- Input validation

#### Integration Tests
- Full user workflows
- Form submissions
- Navigation flows

#### End-to-End Tests (Playwright)
- Browser-based testing with Playwright
- Cross-browser testing (Chromium, Firefox, WebKit)
- Visual regression testing
- User interaction flows
- Chart and UI component testing

### Code Organization Principles

#### Separation of Concerns
- **Models:** Data and business rules
- **Controllers:** Request handling and coordination
- **Services:** Complex business logic
- **Concerns:** Reusable controller logic
- **Helpers:** View-specific logic
- **Views:** Presentation only

#### Naming Conventions
- **Controllers:** Plural, descriptive (`OrdersController`)
- **Models:** Singular, descriptive (`Order`)
- **Services:** Descriptive, action-oriented (`RevenueCalculator`)
- **Concerns:** Descriptive, adjective-like (`Filterable`)

#### File Structure
```
app/
├── controllers/
│   ├── admin/          # Namespaced controllers
│   └── concerns/       # Shared controller logic
├── models/             # ActiveRecord models
├── services/           # Business logic services
├── helpers/            # View helpers
└── views/
    └── admin/          # Namespaced views
```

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
| **Playwright** | End-to-End Testing Framework |

### Key Gems
- `pg` - PostgreSQL adapter
- `tailwindcss-rails` - Tailwind CSS integration
- `turbo-rails` - Hotwire Turbo integration
- `stimulus-rails` - Hotwire Stimulus integration
- `image_processing` - Image variant processing
- `caxlsx_rails` - Excel file generation and export (via `caxlsx` gem)

### Testing Tools
- `capybara` - System testing framework
- `selenium-webdriver` - Browser automation
- `@playwright/test` - Modern E2E testing framework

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
- Animated notifications with auto-dismiss
- Smooth transitions and hover effects
- Consistent spacing and padding
- Custom gradients and shadows
- Interactive charts with click handlers
- Modal dialogs for detailed views
- Responsive table layouts
- Status badges with color coding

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
# Install npm packages
npm install

# Install Playwright browsers (for E2E testing)
npx playwright install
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

### Running Tests

#### Unit and Integration Tests

```bash
# Run all tests
bin/rails test

# Run specific test file
bin/rails test test/models/order_test.rb

# Run system tests
bin/rails test:system
```

#### End-to-End Tests (Playwright)

```bash
# Run all E2E tests
npm run test:e2e

# Run tests in UI mode (interactive)
npm run test:e2e:ui

# Run tests in headed mode (see browser)
npm run test:e2e:headed

# Run tests in debug mode
npm run test:e2e:debug

# Run specific test file
npx playwright test e2e/orders.spec.js
```

**Note:** E2E tests require:
- Test database to be set up: `RAILS_ENV=test bin/rails db:test:prepare`
- Rails server will start automatically during tests (configured in `playwright.config.js`)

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
- ✅ Interactive status tracking with clickable badges
- ✅ Real-time total calculation on order form
- ✅ Advanced filtering by date range and status
- ✅ Sortable table columns (order number, date, customer, total, status)
- ✅ Pagination (10 orders per page)
- ✅ Quick status updates via inline dropdowns
- ✅ Excel export with formatted data

### Cost Tracking
- ✅ Record expenses by category
- ✅ Category summaries
- ✅ Date range filtering
- ✅ All-time and period totals
- ✅ Excel export with category breakdown

### Profit & Loss Analysis
- ✅ Revenue calculation by product type (Pork, Chicken, Delivery)
- ✅ Comprehensive cost allocation to products based on revenue share
- ✅ All cost categories allocated (Production, Packaging, Bubble Wrap, Moisture Bag)
- ✅ Accurate margin percentage calculations
- ✅ Product-specific profit analysis with detailed cost breakdown
- ✅ Period-based and all-time summaries
- ✅ Visual cost allocation breakdown per product

### Dashboard
- ✅ **Timeline Chart:** Orders by date (line chart showing total orders per day)
- ✅ **Status Distribution Pie Chart:** Interactive pie chart showing order status breakdown
- ✅ **Clickable Charts:** Click pie chart segments to view orders by status in modal
- ✅ **Revenue Metrics:** Total revenue, product-specific revenue, and delivery revenue
- ✅ **Sales Metrics:** Total products sold, separated by Pork and Chicken
- ✅ **Cost Metrics:** Total costs with breakdown by category
- ✅ **Order Statistics:** Status counts with visual cards
- ✅ **Date Range Filtering:** Filter dashboard data by date range
- ✅ **Chart.js Integration:** Professional data visualization with Turbo/Hotwire support

### Settings
- ✅ Default price configuration
- ✅ Singleton pattern implementation
- ✅ Pre-fill prices in new orders

### Data Export
- ✅ Excel export for orders (all order details with formatted styling)
- ✅ Excel export for costs (with category breakdown and summaries)
- ✅ Formatted Excel files with custom headers, colors, and column widths
- ✅ Download links in sidebar "Downloads" menu
- ✅ Automatic file naming with current date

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

## 🆕 Recent Improvements

### Enhanced Dashboard
- **Timeline Chart:** Now displays total orders by date (based on `order_date` field) instead of status breakdown
- **Pie Chart:** Interactive status distribution chart with clickable segments
- **Modal Views:** Click any pie chart segment to view filtered orders in a detailed modal
- **Comprehensive Metrics:** Revenue, sales quantities, and costs displayed with product breakdowns

### Improved Margin Calculations
- **Accurate Cost Allocation:** All costs (Production, Packaging, Bubble Wrap, Moisture Bag) are now properly allocated to products
- **Revenue-Based Allocation:** Costs allocated proportionally based on product revenue share
- **Detailed Breakdowns:** Visual cost allocation breakdown showing how each cost category is distributed
- **Better Logic:** Fixed allocation base to use product revenue (excluding delivery) for accurate calculations

### Enhanced Order Management
- **Interactive Status Updates:** Click status badges directly in the table to update order status
- **Sortable Columns:** Click table headers to sort by order number, date, customer, total, or status
- **Better Filtering:** Improved date range and status filtering with preserved parameters
- **Status Cards:** Visual status count cards at the top of orders page

### Code Quality Improvements
- **Service Objects:** Extracted business logic into reusable services (`RevenueCalculator`, `TimelineBuilder`)
- **Controller Concerns:** Reusable filtering, sorting, and pagination logic
- **Better Organization:** Consistent naming conventions and file structure
- **Improved Maintainability:** Cleaner code with better separation of concerns

## 📝 Additional Notes

### Background Image
Place `background.jpg` in `public/` or `app/assets/images/` for custom background.

### Banner Image
Place `NewBanner.png` in `app/assets/images/` for the header banner.

### Excel Export Configuration

The application uses `caxlsx_rails` (via `caxlsx` gem) for Excel file generation. The MIME type for `.xlsx` is automatically registered via `config/initializers/mime_types.rb` and `config/initializers/caxlsx.rb`.

**Export Features:**
- **Orders Export:** Includes order number, dates, customer info, quantities, prices, totals, status, delivery channel, and formatted styling
- **Costs Export:** Includes expense date, category, amount, description, and category summary with totals
- Both exports include formatted headers, custom colors, auto-sized columns, and summary rows

**Accessing Exports:**
- Navigate to the sidebar and click "Downloads" section
- Click "Orders" to download all orders as Excel (`.xlsx` format)
- Click "Costs" to download all costs as Excel (`.xlsx` format)
- Files are automatically named with current date (e.g., `orders_20260126.xlsx`)

### Interactive Charts

The dashboard features two interactive charts powered by Chart.js:

**Timeline Chart (Line Chart):**
- Displays total orders per date based on `order_date` field
- Shows trend over time with smooth line visualization
- Responsive design with hover tooltips

**Status Distribution Pie Chart:**
- Visual breakdown of orders by status (Pending, Preparing, Ready, Delivered, Cancelled)
- Click any segment to view detailed order list in modal
- Color-coded segments matching status badge colors
- Shows count and percentage in tooltips

**Chart Features:**
- Automatic initialization on page load
- Turbo/Hotwire navigation support
- Responsive design
- Custom styling matching application theme

### Customization
- Colors can be adjusted in `app/assets/stylesheets/application.tailwind.css`
- Layout components in `app/views/layouts/`
- Form partials in respective view directories
- Excel export templates in `app/controllers/admin/downloads_controller.rb`
- Chart configurations in dashboard view JavaScript
- Service objects for business logic in `app/services/`
- Controller concerns for reusable logic in `app/controllers/concerns/`

---

## 🚀 Production Deployment

This application uses **Kamal** for Docker-based deployment. Kamal simplifies deploying Rails applications to any server with Docker support.

### Prerequisites

Before deploying, ensure you have:

1. **Production Server** with:
   - Docker installed
   - SSH access configured
   - At least 2GB RAM
   - PostgreSQL 14+ (or use Kamal accessory)

2. **Local Machine** with:
   - Ruby 4.0.1
   - Kamal gem installed (`gem install kamal`)
   - SSH key access to production server
   - Docker (for building images locally, optional)

3. **Domain Name** (optional, for SSL)

### Step 1: Configure Deployment

#### 1.1 Update `config/deploy.yml`

Edit `config/deploy.yml` with your server details:

```yaml
servers:
  web:
    - your-server-ip-or-domain  # Replace with your server IP

# For SSL with Let's Encrypt
proxy:
  ssl: true
  host: your-domain.com  # Your domain name

# For Docker registry (choose one):
# Option 1: Local registry (for same server)
registry:
  server: localhost:5555

# Option 2: Docker Hub
registry:
  server: docker.io
  username: your-dockerhub-username
  password:
    - KAMAL_REGISTRY_PASSWORD

# Option 3: GitHub Container Registry
registry:
  server: ghcr.io
  username: your-github-username
  password:
    - KAMAL_REGISTRY_PASSWORD
```

#### 1.2 Configure Database

**Option A: External PostgreSQL Server**

```yaml
env:
  clear:
    DB_HOST: your-db-server-ip
    DB_USERNAME: your-db-user
  secret:
    - DB_PASSWORD
```

**Option B: Use Kamal Accessory (Recommended for small deployments)**

Uncomment and configure the database accessory in `config/deploy.yml`:

```yaml
accessories:
  db:
    image: postgres:16
    host: your-server-ip
    port: "127.0.0.1:5432:5432"
    env:
      clear:
        POSTGRES_DB: ello_shop_v2_production
        POSTGRES_USER: ello_shop_v2
      secret:
        - POSTGRES_PASSWORD
    directories:
      - data:/var/lib/postgresql/data
```

#### 1.3 Set Up Secrets

Create `.kamal/secrets` file (add to `.gitignore`):

```bash
mkdir -p .kamal
touch .kamal/secrets
chmod 600 .kamal/secrets
```

Add your secrets to `.kamal/secrets`:

```bash
RAILS_MASTER_KEY=your_master_key_from_config/master.key
KAMAL_REGISTRY_PASSWORD=your_registry_password  # If using authenticated registry
DB_PASSWORD=your_database_password  # If using external DB
POSTGRES_PASSWORD=your_postgres_password  # If using Kamal accessory
```

**Important:** Never commit `.kamal/secrets` to version control!

### Step 2: Server Setup

#### 2.1 Install Docker on Server

```bash
# On Ubuntu/Debian
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Start Docker
sudo systemctl start docker
sudo systemctl enable docker
```

#### 2.2 Configure SSH Access

Ensure you can SSH into your server without password:

```bash
# Copy your SSH key to server
ssh-copy-id user@your-server-ip

# Test connection
ssh user@your-server-ip
```

#### 2.3 Set Up Local Registry (if using local registry)

On your server:

```bash
docker run -d -p 5555:5000 --restart=always --name registry registry:2
```

### Step 3: Production Environment Configuration

#### 3.1 Update `config/environments/production.rb`

Uncomment SSL settings if using a proxy:

```ruby
config.assume_ssl = true
config.force_ssl = true
```

#### 3.2 Update Action Mailer Host

In `config/environments/production.rb`:

```ruby
config.action_mailer.default_url_options = { host: "your-domain.com" }
```

### Step 4: Deploy Application

#### 4.1 First-Time Deployment

```bash
# Build and deploy
kamal setup

# This will:
# - Build Docker image
# - Push to registry
# - Create database (if using accessory)
# - Run migrations
# - Start application
```

#### 4.2 Subsequent Deployments

```bash
# Deploy new version
kamal deploy

# Or with specific version
kamal deploy --version=1.2.3
```

#### 4.3 Useful Kamal Commands

```bash
# View logs
kamal app logs -f

# Access Rails console
kamal app exec --interactive --reuse "bin/rails console"

# Run database migrations
kamal app exec "bin/rails db:migrate"

# Access shell
kamal app exec --interactive --reuse "bash"

# Check application status
kamal app details

# Rollback to previous version
kamal rollback

# Stop application
kamal app stop

# Start application
kamal app start

# Restart application
kamal app restart
```

### Step 5: Post-Deployment Tasks

#### 5.1 Initialize Settings

```bash
kamal app exec "bin/rails runner 'Setting.instance'"
```

#### 5.2 Verify Deployment

1. Check application health:
   ```bash
   curl http://your-server-ip/up
   ```

2. Access application:
   - Without domain: `http://your-server-ip`
   - With domain: `https://your-domain.com`

#### 5.3 Set Up Monitoring (Optional)

Consider setting up:
- **Health checks:** `/up` endpoint
- **Log monitoring:** `kamal app logs`
- **Error tracking:** Sentry, Rollbar, etc.
- **Uptime monitoring:** UptimeRobot, Pingdom, etc.

### Step 6: Database Management

#### 6.1 Run Migrations

```bash
kamal app exec "bin/rails db:migrate"
```

#### 6.2 Database Console

```bash
kamal app exec --interactive --reuse "bin/rails dbconsole --include-password"
```

#### 6.3 Backup Database

```bash
# If using Kamal accessory
kamal accessory exec db "pg_dump -U ello_shop_v2 ello_shop_v2_production > /tmp/backup.sql"

# Copy backup locally
kamal accessory exec db "cat /tmp/backup.sql" > backup_$(date +%Y%m%d).sql
```

### Troubleshooting

#### Application Won't Start

```bash
# Check logs
kamal app logs

# Check container status
kamal app details

# Restart application
kamal app restart
```

#### Database Connection Issues

```bash
# Verify database is running (if using accessory)
kamal accessory details db

# Check database connection
kamal app exec "bin/rails runner 'ActiveRecord::Base.connection'"
```

#### SSL Certificate Issues

If using Let's Encrypt:
- Ensure domain DNS points to server IP
- Check proxy logs: `kamal proxy logs`
- Verify SSL configuration in `config/deploy.yml`

#### Asset Issues

```bash
# Recompile assets
kamal app exec "bin/rails assets:precompile"

# Clear asset cache
kamal app exec "bin/rails tmp:clear"
```

### Production Checklist

Before going live, ensure:

- [ ] All environment variables are set
- [ ] Database is configured and accessible
- [ ] SSL certificate is installed (if using HTTPS)
- [ ] Settings are initialized
- [ ] Database migrations are run
- [ ] Application is accessible
- [ ] Health check endpoint works (`/up`)
- [ ] Logs are being monitored
- [ ] Backup strategy is in place
- [ ] Domain DNS is configured (if using custom domain)

### Scaling

To scale horizontally:

1. Add more servers to `config/deploy.yml`:
   ```yaml
   servers:
     web:
       - server1.example.com
       - server2.example.com
   ```

2. Use a load balancer (nginx, HAProxy, etc.)

3. Split job processing:
   ```yaml
   servers:
     web:
       - server1.example.com
     job:
       hosts:
         - server2.example.com
       cmd: bin/jobs
   ```

### Security Best Practices

1. **Keep secrets secure:**
   - Never commit `.kamal/secrets`
   - Use environment variables for sensitive data
   - Rotate secrets regularly

2. **Update regularly:**
   - Keep Docker images updated
   - Update gems: `bundle update`
   - Update system packages on server

3. **Monitor access:**
   - Use SSH keys (disable password auth)
   - Configure firewall rules
   - Enable fail2ban

4. **Backup regularly:**
   - Database backups
   - Application data backups
   - Configuration backups

### Alternative Deployment Options

If Kamal doesn't fit your needs, consider:

- **Heroku:** `git push heroku main`
- **Railway:** Connect GitHub repo
- **Render:** Connect GitHub repo
- **DigitalOcean App Platform:** Connect GitHub repo
- **AWS Elastic Beanstalk:** Use EB CLI
- **Docker Compose:** Manual Docker deployment

---

## 📄 License

[Add your license information here]

---

## 👥 Contributors

[Add contributor information here]

---

**Built with ❤️ using Ruby on Rails**
