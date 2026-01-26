# Deployment Guide - Step by Step

## Quick Deployment Checklist

Before deploying, you need:

1. **Server Information:**
   - Server IP address or domain name
   - SSH access (username and key)
   - Docker installed on server

2. **Domain (Optional):**
   - Domain name (if using SSL)
   - DNS configured to point to server IP

3. **Registry (Choose one):**
   - Local registry (same server) - Simplest
   - Docker Hub account
   - GitHub Container Registry

## Step 1: Configure Server Details

Edit `config/deploy.yml` and update:

```yaml
servers:
  web:
    - YOUR_SERVER_IP_OR_DOMAIN  # Replace 192.168.0.1 with your server
```

## Step 2: Choose Registry Option

### Option A: Local Registry (Recommended for single server)

Keep the default:
```yaml
registry:
  server: localhost:5555
```

Then on your server, run:
```bash
docker run -d -p 5555:5000 --restart=always --name registry registry:2
```

### Option B: Docker Hub

```yaml
registry:
  server: docker.io
  username: your-dockerhub-username
  password:
    - KAMAL_REGISTRY_PASSWORD
```

Add to `.kamal/secrets`:
```bash
KAMAL_REGISTRY_PASSWORD=your_dockerhub_token
```

## Step 3: Configure Database

The deploy.yml is already configured with PostgreSQL accessory. Just update the host:

```yaml
accessories:
  db:
    host: YOUR_SERVER_IP  # Same as web server
```

Add PostgreSQL password to `.kamal/secrets`:
```bash
POSTGRES_PASSWORD=your_secure_password_here
```

## Step 4: SSL Configuration (Optional)

If you have a domain, uncomment in `config/deploy.yml`:

```yaml
proxy:
  ssl: true
  host: your-domain.com
```

And enable SSL in `config/environments/production.rb`:
```ruby
config.assume_ssl = true
config.force_ssl = true
```

## Step 5: Deploy!

```bash
# First time setup (builds image, creates DB, runs migrations)
kamal setup

# Regular deployments
kamal deploy
```

## Common Commands

```bash
# View logs
kamal app logs -f

# Rails console
kamal app exec --interactive --reuse "bin/rails console"

# Run migrations
kamal app exec "bin/rails db:migrate"

# Initialize settings
kamal app exec "bin/rails runner 'Setting.instance'"

# Check status
kamal app details
```
