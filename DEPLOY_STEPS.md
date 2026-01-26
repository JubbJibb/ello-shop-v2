# 🚀 Deployment Steps - Quick Guide

## Before You Start

You need to provide:
1. **Server IP address** or domain name
2. **SSH access** to the server (username and key)
3. **Domain name** (optional, for SSL)

## Step 1: Update Server Configuration

Edit `config/deploy.yml` and replace `192.168.0.1` with your actual server IP:

```yaml
servers:
  web:
    - YOUR_SERVER_IP  # Replace this

accessories:
  db:
    host: YOUR_SERVER_IP  # Replace this (same as web server)
```

## Step 2: Set PostgreSQL Password

Edit `.kamal/secrets` and replace `change_me_to_secure_password` with a strong password:

```bash
# Generate a secure password:
openssl rand -base64 32

# Then update .kamal/secrets:
POSTGRES_PASSWORD=your_generated_password_here
```

## Step 3: Prepare Your Server

SSH into your server and run:

```bash
# Install Docker (if not already installed)
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo systemctl start docker
sudo systemctl enable docker

# Start local registry (for local registry option)
docker run -d -p 5555:5000 --restart=always --name registry registry:2

# Ensure SSH key access works
# Test: ssh user@your-server-ip (should not ask for password)
```

## Step 4: Deploy!

From your local machine:

```bash
# First deployment (builds, creates DB, runs migrations)
kamal setup

# If successful, initialize settings:
kamal app exec "bin/rails runner 'Setting.instance'"
```

## Step 5: Verify Deployment

```bash
# Check application status
kamal app details

# View logs
kamal app logs -f

# Test health endpoint
curl http://YOUR_SERVER_IP/up
```

## Step 6: Access Your Application

- **Without domain:** `http://YOUR_SERVER_IP`
- **With domain:** Configure DNS and SSL (see below)

## Optional: SSL Setup

If you have a domain:

1. Update `config/deploy.yml`:
```yaml
proxy:
  ssl: true
  host: your-domain.com
```

2. Update `config/environments/production.rb`:
```ruby
config.assume_ssl = true
config.force_ssl = true
```

3. Deploy again:
```bash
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

# Database console
kamal app exec --interactive --reuse "bin/rails dbconsole --include-password"

# Restart application
kamal app restart

# Rollback to previous version
kamal rollback
```

## Troubleshooting

**Can't connect to server:**
- Check SSH key is added: `ssh-copy-id user@server-ip`
- Verify server IP is correct

**Docker not found:**
- Install Docker on server (see Step 3)

**Database connection errors:**
- Check PostgreSQL accessory is running: `kamal accessory details db`
- Verify POSTGRES_PASSWORD in `.kamal/secrets`

**Build fails:**
- Check Docker is running locally
- Verify all dependencies in Gemfile
