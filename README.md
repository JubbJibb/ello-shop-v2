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
  - Responsive layouts with top navigation bar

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
├── Top Navigation Bar (partial: layouts/_top_nav.html.erb)
│   ├── Brand: paw icon (🐾) + "Ellö Admin" (links to dashboard)
│   ├── Main links: Dashboard, Order, Cost, Margin, Setting
│   ├── Active state: dark brown pill (#523519) with white text, no shadow
│   ├── Stats dropdown (order statistics)
│   ├── Download dropdown (Orders/Costs Excel export)
│   └── Mobile: hamburger menu with collapsible nav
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

**Table Name:** `orders`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | bigint | PRIMARY KEY, NOT NULL | Auto-incrementing ID |
| `order_number` | string | UNIQUE, indexed | Auto-generated format: `ELYYYYMMDD-###` |
| `customer_name` | string | NOT NULL | Customer name |
| `customer_address` | text | NOT NULL | Customer delivery address |
| `pork_quantity` | integer | >= 0 | Quantity of pork cookies ordered |
| `chicken_quantity` | integer | >= 0 | Quantity of chicken cookies ordered |
| `pork_unit_price` | decimal(10,2) | | Price per unit for pork cookies |
| `chicken_unit_price` | decimal(10,2) | | Price per unit for chicken cookies |
| `delivery_cost` | decimal(10,2) | | Delivery fee |
| `total_cost` | decimal(10,2) | NOT NULL, default: 0.0 | Calculated total cost |
| `status` | integer | NOT NULL, default: 0 | Order status enum (0=pending, 1=preparing, 2=ready, 3=delivered, 4=cancelled) |
| `delivery_channel` | string | default: 0 | Delivery method enum (0=home_delivery, 1=pickup) |
| `order_date` | date | NOT NULL | Date when order was placed |
| `delivery_date` | date | NOT NULL | Scheduled delivery date |
| `created_at` | timestamp | NOT NULL | Record creation timestamp |
| `updated_at` | timestamp | NOT NULL | Record update timestamp |

**Indexes:**
- `index_orders_on_order_number` (UNIQUE)

#### Costs Table
Tracks expenses by category for cost analysis. Supports 3 main categories with detailed tracking.

**Table Name:** `costs`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | bigint | PRIMARY KEY, NOT NULL | Auto-incrementing ID |
| `category` | string | NOT NULL, indexed | Cost category enum (see categories below) |
| `amount` | decimal(10,2) | NOT NULL, > 0, default: 0.0 | Expense amount in Thai Baht |
| `description` | text | max: 1000 chars | Optional description/notes |
| `expense_date` | date | NOT NULL, indexed | Date when expense occurred |
| `order_date` | date | | Order date (required for cookie_cost) |
| `amount_kg` | decimal(10,2) | | Amount to order in kg (required for cookie_cost) |
| `receive_date` | date | | Receive date (required for cookie_cost) |
| `amount_to_pack` | decimal(10,2) | | Amount to pack for sell (required for cookie_cost) |
| `product_type` | string | | Product type enum: 'pork' or 'chicken' (required for cookie_cost) |
| `created_at` | timestamp | NOT NULL | Record creation timestamp |
| `updated_at` | timestamp | NOT NULL | Record update timestamp |

**Cost Categories:**
1. **Cookie Cost (ต้นทุนค่าคุกกี้)** - `cookie_cost`
   - Requires: `order_date`, `amount_kg`, `receive_date`, `amount_to_pack`, `product_type`
   - Tracks production costs for pork and chicken cookies separately

2. **Packaging & Others (ค่าแพคเกจและอื่นๆ)** - Multiple subcategories:
   - `bag_cost` - Bag Cost (ค่าถุง)
   - `box_cost` - Box Cost (ค่ากล่อง)
   - `bubble_wrap_cost` - Bubble Wrap Cost (ค่า bubble)
   - `tape_cost` - Tape Cost (ค่า เทป)
   - `moisture_bag_cost` - Moisture Bag Cost (ค่า ซองกันชื้น)
   - `free_gift_cost` - Free Gift Cost (ค่า ของแถม)

3. **Marketing (ค่า Marketing)** - `marketing_cost`
   - General marketing expenses

**Indexes:**
- `index_costs_on_category`
- `index_costs_on_expense_date`

#### Settings Table
Singleton configuration for default prices and application settings.

**Table Name:** `settings`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | bigint | PRIMARY KEY, NOT NULL | Auto-incrementing ID |
| `pork_unit_price` | decimal(10,2) | NOT NULL, > 0, default: 60.0 | Default price per unit for pork cookies |
| `chicken_unit_price` | decimal(10,2) | NOT NULL, > 0, default: 60.0 | Default price per unit for chicken cookies |
| `default_delivery_cost` | decimal(10,2) | NOT NULL, >= 0, default: 0.0 | Default delivery fee |
| `created_at` | timestamp | NOT NULL | Record creation timestamp |
| `updated_at` | timestamp | NOT NULL | Record update timestamp |

**Note:** Uses singleton pattern - only one record should exist system-wide.

#### Order Items Table
Legacy table for order items (currently not actively used in v2).

**Table Name:** `order_items`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | bigint | PRIMARY KEY, NOT NULL | Auto-incrementing ID |
| `order_id` | bigint | FOREIGN KEY, NOT NULL | References orders.id |
| `product_flavor` | string | | Product flavor name |
| `quantity` | integer | | Item quantity |
| `unit_price` | decimal | | Price per unit |
| `created_at` | timestamp | NOT NULL | Record creation timestamp |
| `updated_at` | timestamp | NOT NULL | Record update timestamp |

**Foreign Keys:**
- `order_items.order_id` → `orders.id`

#### Tracking Histories Table
Tracks order status change history (legacy, currently not actively used).

**Table Name:** `tracking_histories`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | bigint | PRIMARY KEY, NOT NULL | Auto-incrementing ID |
| `order_id` | bigint | FOREIGN KEY, NOT NULL | References orders.id |
| `status` | string | | Status value |
| `note` | text | | Optional note |
| `created_at` | timestamp | NOT NULL | Record creation timestamp |
| `updated_at` | timestamp | NOT NULL | Record update timestamp |

**Foreign Keys:**
- `tracking_histories.order_id` → `orders.id`

#### Products Table
Legacy table for products (currently not actively used in v2).

**Table Name:** `products`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | bigint | PRIMARY KEY, NOT NULL | Auto-incrementing ID |
| `name` | string | | Product name |
| `flavor` | string | | Product flavor |
| `price` | decimal | | Product price |
| `active` | boolean | | Active status |
| `created_at` | timestamp | NOT NULL | Record creation timestamp |
| `updated_at` | timestamp | NOT NULL | Record update timestamp |

### Database Relationships

#### Entity Relationship Diagram (ERD)

The following diagram shows the database structure and relationships:

```mermaid
erDiagram
    ORDERS ||--o{ ORDER_ITEMS : "has many"
    ORDERS ||--o{ TRACKING_HISTORIES : "has many"
    
    ORDERS {
        bigint id PK
        string order_number UK "ELYYYYMMDD-###"
        string customer_name
        text customer_address
        integer pork_quantity
        integer chicken_quantity
        decimal pork_unit_price
        decimal chicken_unit_price
        decimal delivery_cost
        decimal total_cost
        integer status "enum: pending/preparing/ready/delivered/cancelled"
        string delivery_channel "enum: home_delivery/pickup"
        date order_date
        date delivery_date
        timestamp created_at
        timestamp updated_at
    }
    
    COSTS {
        bigint id PK
        string category "enum: cookie_cost/bag_cost/box_cost/etc"
        decimal amount
        text description
        date expense_date
        date order_date "for cookie_cost"
        decimal amount_kg "for cookie_cost"
        date receive_date "for cookie_cost"
        decimal amount_to_pack "for cookie_cost"
        string product_type "enum: pork/chicken for cookie_cost"
        timestamp created_at
        timestamp updated_at
    }
    
    SETTINGS {
        bigint id PK
        decimal pork_unit_price
        decimal chicken_unit_price
        decimal default_delivery_cost
        timestamp created_at
        timestamp updated_at
    }
    
    ORDER_ITEMS {
        bigint id PK
        bigint order_id FK
        string product_flavor
        integer quantity
        decimal unit_price
        timestamp created_at
        timestamp updated_at
    }
    
    TRACKING_HISTORIES {
        bigint id PK
        bigint order_id FK
        string status
        text note
        timestamp created_at
        timestamp updated_at
    }
    
    PRODUCTS {
        bigint id PK
        string name
        string flavor
        decimal price
        boolean active
        timestamp created_at
        timestamp updated_at
    }
```

**Legend:**
- **PK** = Primary Key
- **FK** = Foreign Key
- **UK** = Unique Key
- Solid lines = Active relationships
- Dashed lines = Legacy/unused relationships

#### Visual Relationship Map

```
┌─────────────────────────────────────────────────────────────────┐
│                         DATABASE SCHEMA                          │
└─────────────────────────────────────────────────────────────────┘

┌──────────────────┐
│     orders       │ (Main Entity)
├──────────────────┤
│ id (PK)          │
│ order_number (U) │◄────┐
│ customer_name    │     │
│ customer_address │     │
│ pork_quantity    │     │
│ chicken_quantity │     │
│ pork_unit_price  │     │
│ chicken_unit_price│    │
│ delivery_cost    │     │
│ total_cost       │     │
│ status (enum)    │     │
│ delivery_channel │     │
│ order_date       │     │
│ delivery_date    │     │
│ created_at       │     │
│ updated_at       │     │
└──────────────────┘     │
                          │
         ┌────────────────┼────────────────┐
         │                │                │
         │                │                │
┌────────▼────────┐  ┌────▼─────────┐  ┌──▼──────────────┐
│  order_items    │  │tracking_     │  │    costs        │
│  (Legacy)       │  │  histories   │  │  (Independent) │
├─────────────────┤  │  (Legacy)    │  ├─────────────────┤
│ id (PK)         │  ├──────────────┤  │ id (PK)         │
│ order_id (FK)   │──┤ id (PK)      │  │ category        │
│ product_flavor  │  │ order_id(FK) │──│ amount          │
│ quantity        │  │ status       │  │ description      │
│ unit_price      │  │ note         │  │ expense_date    │
│ created_at      │  │ created_at   │  │ order_date      │
│ updated_at      │  │ updated_at   │  │ amount_kg       │
└─────────────────┘  └──────────────┘  │ receive_date    │
                                      │ amount_to_pack  │
                                      │ product_type    │
                                      │ created_at      │
                                      │ updated_at      │
                                      └─────────────────┘

┌──────────────────┐
│    settings      │ (Singleton)
├──────────────────┤
│ id (PK)          │
│ pork_unit_price  │
│ chicken_unit_price│
│ default_delivery │
│   _cost          │
│ created_at       │
│ updated_at       │
└──────────────────┘
     (Only 1 record)

┌──────────────────┐
│    products      │ (Legacy/Unused)
├──────────────────┤
│ id (PK)          │
│ name             │
│ flavor           │
│ price            │
│ active           │
│ created_at       │
│ updated_at       │
└──────────────────┘
```

#### Relationship Details

**One-to-Many Relationships:**

1. **Order → Order Items**
   - `Order` has many `OrderItem` (via `order_id` foreign key)
   - `OrderItem` belongs to `Order`
   - **Note:** Currently not actively used in v2 - orders store quantities directly

2. **Order → Tracking Histories**
   - `Order` has many `TrackingHistory` (via `order_id` foreign key)
   - `TrackingHistory` belongs to `Order`
   - **Note:** Currently not actively used in v2 - status is stored directly on Order

**Independent Entities:**

3. **Cost**
   - Independent entity with no foreign key relationships
   - Tracks expenses by category
   - Can be linked to orders conceptually via dates, but no database relationship

4. **Setting**
   - Independent singleton entity
   - No relationships
   - Used by Order model via `Setting.instance` method

5. **Product**
   - Legacy table, currently not used in v2
   - No active relationships

#### Relationship Summary

| Parent Entity | Relationship Type | Child Entity | Foreign Key | Active |
|---------------|------------------|--------------|-------------|--------|
| `Order` | One-to-Many | `OrderItem` | `order_id` | No (Legacy) |
| `Order` | One-to-Many | `TrackingHistory` | `order_id` | No (Legacy) |
| `Setting` | Singleton | - | - | Yes |
| `Cost` | Independent | - | - | Yes |
| `Product` | Independent | - | - | No (Legacy) |

#### Conceptual Relationships (Application Level)

While there are no direct database foreign keys between `Order` and `Cost`, they are related conceptually:

- **Costs** can be associated with orders through:
  - Date ranges (costs and orders within the same period)
  - Product types (cookie costs for pork/chicken)
  - Revenue-based allocation (costs allocated to products based on revenue share)

- **Settings** influence `Order` creation:
  - Default prices pre-filled in new orders
  - Accessed via `Setting.instance` singleton method

### Database Constraints

#### Primary Keys
- All tables have `id` as primary key (bigint, auto-increment)

#### Unique Constraints
- `orders.order_number` - Must be unique (enforced by database index)

#### Foreign Key Constraints
- `order_items.order_id` → `orders.id` (CASCADE on delete)
- `tracking_histories.order_id` → `orders.id` (CASCADE on delete)

#### Check Constraints (Application Level)
- `orders.status` - Must be one of: pending, preparing, ready, delivered, cancelled
- `orders.delivery_channel` - Must be one of: home_delivery, pickup
- `costs.category` - Must be one of the defined cost categories
- `costs.product_type` - Must be 'pork' or 'chicken' (when category is cookie_cost)
- `costs.amount` - Must be greater than 0
- `settings.pork_unit_price` - Must be greater than 0
- `settings.chicken_unit_price` - Must be greater than 0
- `settings.default_delivery_cost` - Must be greater than or equal to 0

#### Not Null Constraints
- `orders`: customer_name, customer_address, order_date, delivery_date, status, total_cost
- `costs`: category, amount, expense_date
- `settings`: pork_unit_price, chicken_unit_price, default_delivery_cost
- `order_items`: order_id
- `tracking_histories`: order_id

### Indexes

**Performance Indexes:**
- `index_orders_on_order_number` (UNIQUE) - Fast order lookup by order number
- `index_costs_on_category` - Fast filtering by cost category
- `index_costs_on_expense_date` - Fast date range queries for costs
- `index_order_items_on_order_id` - Fast lookup of items for an order
- `index_tracking_histories_on_order_id` - Fast lookup of history for an order

### Migrations
All migrations are located in `db/migrate/`:
- Order creation and modifications
- Cost tracking setup (including new fields for cookie costs)
- Settings configuration
- Legacy tables (order_items, tracking_histories, products)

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
- **Top Navigation Bar:** Fixed top bar with paw icon (🐾) + "Ellö Admin" branding, main links (Dashboard, Order, Cost, Margin, Setting), Stats and Download dropdowns. Active menu item is a dark brown (#523519) pill with white text and no shadow.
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
- Top nav collapses to hamburger menu on mobile with full nav and dropdowns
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
- ✅ Record expenses by 3 main categories:
  - **Cookie Cost (ต้นทุนค่าคุกกี้):** Track production costs with order date, amount (kg), receive date, amount to pack, separated by pork and chicken
  - **Packaging & Others (ค่าแพคเกจและอื่นๆ):** 6 subcategories (Bag, Box, Bubble Wrap, Tape, Moisture Bag, Free Gift)
  - **Marketing (ค่า Marketing):** Marketing expenses
- ✅ Category summaries with visual charts
- ✅ Date range filtering
- ✅ Period totals by category
- ✅ Cost distribution visualization (Pie and Bar charts)
- ✅ Excel export with category breakdown
- ✅ Create entry buttons in each category section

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
- ✅ Download links in top nav "Download" dropdown (Orders / Costs)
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

### Navigation & Branding
- **Top nav branding:** Paw icon (🐾) before "Ellö Admin", no version label. Brand links to dashboard.
- **Active state:** Current section is a dark brown (#523519) pill with white text; no shadow or extra border.
- **Layout:** Fixed top navigation bar (not sidebar) with Dashboard, Order, Cost, Margin, Setting; Stats and Download dropdowns; mobile hamburger menu.

### Enhanced Cost Management System
- **Reorganized Cost Categories:** Costs now organized into 3 main categories:
  - **Cookie Cost (ต้นทุนค่าคุกกี้):** Detailed tracking with order date, amount (kg), receive date, amount to pack, separated by pork and chicken products
  - **Packaging & Others (ค่าแพคเกจและอื่นๆ):** 6 subcategories (Bag, Box, Bubble Wrap, Tape, Moisture Bag, Free Gift)
  - **Marketing (ค่า Marketing):** Marketing expense tracking
- **Cost Visualization:** Added pie chart and bar chart to visualize cost distribution by category
- **Category-Specific Entry:** "Create Entry" buttons in each cost section that pre-select the appropriate category
- **Separate Product Display:** Cookie costs now display pork and chicken on separate rows for better clarity
- **Grouped Summary:** Cost summary cards grouped in a single container frame with total cost
- **Costs Page Styling:** Costs index uses the same layout and color pattern as Orders (containers with `border-2 border-[#d5b899]`, gradient backgrounds, summary cards with solid #523519 icon boxes, primary buttons `bg-[#7d634a] hover:bg-[#f5ae69]`, table headers `from-[#ecfccb] to-[#d5b899]`).
- **Packaging & Others Sort:** Date column in Packaging & Others is sortable; click the Date header to toggle asc/desc. Sort is applied via `reorder` so it overrides the default order.

### Enhanced Dashboard
- **Timeline Chart:** Now displays total orders by date (based on `order_date` field) instead of status breakdown
- **Pie Chart:** Interactive status distribution chart with clickable segments
- **Modal Views:** Click any pie chart segment to view filtered orders in a detailed modal
- **Comprehensive Metrics:** Revenue, sales quantities, and costs displayed with product breakdowns

### Improved Margin Calculations
- **Accurate Cost Allocation:** All costs (Cookie Cost, Packaging & Others, Marketing) are now properly allocated to products
- **Revenue-Based Allocation:** Costs allocated proportionally based on product revenue share
- **Cookie Cost Direct Allocation:** Cookie costs allocated directly by product type (pork/chicken)
- **Packaging & Marketing Allocation:** Packaging and marketing costs allocated based on revenue share
- **Detailed Breakdowns:** Visual cost allocation breakdown showing how each cost category is distributed
- **Better Logic:** Fixed allocation base to use product revenue (excluding delivery) for accurate calculations

### Enhanced Order Management
- **Interactive Status Updates:** Click status badges directly in the table to update order status
- **Sortable Columns:** Click table headers to sort by order number, date, customer, total, or status
- **Better Filtering:** Improved date range and status filtering with preserved parameters
- **Status Cards:** Visual status count cards at the top of orders page

### Settings Page
- **Settings (show):** `/admin/setting` — Edit button is in the top right of the Default Prices container, next to the "Default Prices" heading. Tabs for Default Prices and Cost Categories; Cost Categories tab links to cost categories management.
- **Settings (edit):** `/admin/setting/edit` — Layout matches the settings show page: same banner, header ("Settings" / "Configure default prices and cost categories"), Back to Settings in header, same tabs (Default Prices active, Cost Categories links to show with `#categories`). Form uses the same 3-column grid for Pork, Chicken, and Default Delivery Cost cards. Cancel and Update Settings appear together in one row at the bottom of the container.

### Code Quality Improvements
- **Service Objects:** Extracted business logic into reusable services (`RevenueCalculator`, `TimelineBuilder`)
- **Controller Concerns:** Reusable filtering, sorting, and pagination logic
- **Better Organization:** Consistent naming conventions and file structure
- **Improved Maintainability:** Cleaner code with better separation of concerns
- **Form Validation:** Dynamic required field management based on selected category
- **Inline Error Messages:** User-friendly error display for all form fields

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
- Use the top nav **Download** dropdown
- Choose **Orders** to download all orders as Excel (`.xlsx` format)
- Choose **Costs** to download all costs as Excel (`.xlsx` format)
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
