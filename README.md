Project Overview
Ello Shop v2 — Ruby on Rails 8.1.2 app for managing dog cookie orders.

Tech Stack
Backend: Rails 8.1.2, PostgreSQL
Frontend: Tailwind CSS, DaisyUI, Stimulus, Turbo
Deployment: Kamal, Docker

Core Features
Order Management System
Create, read, update, delete orders
Auto-generated order numbers (format: ELYYYYMMDD-###)
Status tracking: pending → preparing → ready → delivered → cancelled
Delivery channels: home_delivery, pickup
Products
Two flavors: Pork and Chicken
Quantity-based ordering
Auto-calculated totals (฿60 per unit for both)

Admin Interface
Dashboard with stats (total orders, preparing, delivered, revenue)

Order listing table
Order detail view
Order form with real-time total calculation

Database Models
Order: Main order entity with customer info, quantities, status, delivery details
OrderItem: Created but not fully integrated
Product: Created but not fully utilized
TrackingHistory: Created but not fully utilized

Current Routes
/ → Admin orders index
/admin/orders → Orders listing
/admin/orders/:id → Order details
/admin/orders/new → Create order
/admin/orders/:id/edit → Edit order
