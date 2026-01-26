# Ello Shop v2 🍪

Ruby on Rails 8.1.2 app for managing dog cookie orders.

---

## 📦 Tech Stack & Versions

| Technology | Version | Purpose |
|------------|---------|---------|
| **Ruby** | 4.0.1 | Programming Language |
| **Rails** | 8.1.2 | Web Framework |
| **PostgreSQL** | 14 | Database |
| **Tailwind CSS** | 3.x | Styling |
| **DaisyUI** | Latest | UI Components |
| **Stimulus** | 3.x | JavaScript Framework |
| **Turbo** | 8.x | SPA-like Experience |
| **Kamal** | 2.x | Deployment |

**App Version:** `1.0.0`


---

## ✨ Core Features

### Order Management System
- ✅ Create, read, update, delete orders
- ✅ Auto-generated order numbers (format: `ELYYYYMMDD-###`)
- ✅ Status tracking: `pending` → `preparing` → `ready` → `delivered` → `cancelled`

### Delivery Channels
- 🏠 Home delivery
- 📦 Pickup

### Products
Two flavors:
- 🥓 **Pork** - ฿60/unit
- 🍗 **Chicken** - ฿60/unit

### Admin Interface
- 📊 Dashboard with stats (total orders, preparing, delivered, revenue)
- 📋 Order listing table
- 📝 Order detail view
- 📄 Order form with real-time total calculation

---

## 📊 Database Models

### Order
Main order entity with:
- Customer information
- Quantities
- Status
- Delivery details

### OrderItem
Created but not fully integrated

### Product
Created but not fully utilized

### TrackingHistory
Created but not fully utilized

---

## 🗺️ Current Routes
- / → Admin orders index
- /admin/orders → Orders listing
- /admin/orders/:id → Order details
- /admin/orders/new → Create order
- /admin/orders/:id/edit → Edit order

---

## 🚀 Getting Started

### Prerequisites
- Ruby 4.0.1
- Rails 8.1.2
- PostgreSQL 14

### Installation
1. **Clone the repository**

    ```bash
    git clone https://github.com/JubJubJib/ello-shop-v2.git
    cd ello-shop-v2
    ```

2. **Install Dependencies**

    ```bash
    bundle install
    ```

3. **Setup Database**
    ```bash
    rails db:create
    rails db:migrate
    rails db:seed
    ```

4. **Start the server**
    ```bash
    rails server
    ```

5. **Visit the app**
    Open [http://localhost:3000](http://localhost:3000) in your browser.
