# DEV_DOC.md - Developer Documentation

## Overview

This documentation is intended for **developers** who need to set up, build, and maintain the Inception project. This guide covers environment setup, building the project, managing containers and volumes, and understanding the project's data persistence strategy.


## Prerequisites

### System Requirements

- **Operating System**: Linux (Debian/Ubuntu/Mx-linux recommended), macOS, or Windows with WSL2
- **Docker**: Docker Engine (latest stable version)
  ```bash
  docker --version
  ```
- **Docker Compose**: Version V2 or higher
  ```bash
  docker-compose --version
  ```
- **Git**: For version control
  ```bash
  git --version
  ```
- **Make**: For running make commands (optional but recommended)
  ```bash
  make --version
  ```
- **RAM**: Minimum 4GB free
- **Disk Space**: Minimum 15GB free

### Installing Prerequisites

#### On Ubuntu/Debian:

```bash
# Update package lists
sudo apt-get update

# Install Docker
sudo apt-get install -y docker.io

# Install Docker Compose
sudo apt-get install -y docker-compose

# Install Git
sudo apt-get install -y git

# Install Make
sudo apt-get install -y make

# Add your user to docker group (avoid needing sudo)
sudo usermod -aG docker $USER
newgrp docker
```

---

## Environment Setup

### Step 1: Clone the Repository

```bash
# Clone from your repository
git clone < url repo >
cd inception

# Or if you already have the directory
cd /path/to/inception
```

### Step 2: Verify Directory Structure

```bash
# Check if the required structure exists
ls -la

# You should see:
# - docker-compose.yml
# - Makefile
# - srcs/ or requirements/
# - README.md
```

### Step 3: Verify Docker Installation

```bash
# Test Docker daemon
docker ps

# Test Docker Compose
docker-compose --version

# Test permissions (should not need sudo)
docker run hello-world
```

### Step 4: Prepare Network and Volumes

```bash
# Docker will automatically create network and volumes on first run
# But you can pre-create them if desired:
docker network create inception_net
docker volume create mariadb_data
docker volume create wordpress_data
```

### Step 5: Configure Your System Hosts File

For local development, map your domain to localhost:

**On Linux/macOS:**
```bash
# Edit hosts file
sudo nano /etc/hosts

# Add this line
127.0.0.1 ael-gady.42.fr
```

**On Windows (in WSL2):**
```bash
# Edit Windows hosts file from WSL2
sudo nano /mnt/c/Windows/System32/drivers/etc/hosts

# Add this line
127.0.0.1 ael-gady.42.fr
```

---

## Configuration Files

### Setting Up Secrets
The project uses Docker secrets for sensitive data. Secrets are already configured in the secrets/ directory with default passwords.

For production, you should change these:
```bash
# Generate secure passwords
openssl rand -base64 32 > secrets/db_root_password.txt
openssl rand -base64 32 > secrets/db_password.txt
openssl rand -base64 32 > secrets/wp_admin_password.txt
openssl rand -base64 32 > secrets/wp_user_password.txt
openssl rand -base64 32 > secrets/ftp_pass.txt

# Set proper permissions
chmod 600 secrets/*.txt
```
**=> Important:** Never commit actual secret files to Git. The .gitignore should exclude them.

### Directory Structure

```
inception/
├── Makefile                      # Build automation
├── README.md                     # Project overview
├── DEV_DOC.md                    # Developer documentation
├── USER_DOC.md                   # User documentation
├── .env                          # Environment variables (secret)
├── secrets/                      # Credential files
│   ├── db_password.txt
│   ├── db_root_password.txt
│   ├── wp_admin_password.txt
│   ├── wp_user_password.txt
│   ├── ftp_user.txt
│   └── ftp_password.txt
│
└── srcs/
    ├── docker-compose.yml        # Service definitions
    ├── requirements/
       ├── nginx/
       │   ├── Dockerfile       # Nginx container image
       │   ├── conf/
       │   │   └── nginx.conf    # Nginx configuration
       │   └── tools/
       │       └── engineX.sh    # Nginx setup script
       │
       ├── wordpress/
       │   ├── Dockerfile       # WordPress container image
       │   ├── tools/
       │        └── wp_setup.sh  # WordPress setup script
       │   
       │
       ├── mariadb/
       │   ├── Dockerfile       # MariaDB container image
       │   ├── conf/
       │   │   └── maria-sharapova.conf
       │   └── tools/
       │       └── db_maria.sh  # Database setup script
       │
       └── bonus/
           ├── redis/            # Redis caching
           ├── ftp/              # FTP server
           ├── adminer/          # Database UI
           ├── cadvisor/         # Container monitoring
           └── static-website/   # Static site
```

### Makefile

The Makefile provides convenient commands:

```bash
# See all available commands
make help

# Common commands:
make              # Build and start everything
make up           # Start all containers
make down         # Stop and remove containers
make stop         # Stop without removing
make clean        # Remove containers and clean up
make fclean       # Full clean (remove volumes too)
make re           # Rebuild everything
make logs         # View logs
```
### Using Docker Compose Directly
```bash
# From the project root, the docker-compose.yml is in srcs/
# You can run docker-compose from the root directory with -f flag, or cd into srcs/

# Option 1: From project root with -f flag
docker compose -f srcs/docker-compose.yml build
docker compose -f srcs/docker-compose.yml up -d

# Option 2: Navigate to srcs directory (recommended)
cd srcs
docker compose build
docker compose up -d
docker compose logs -f
docker compose down
docker compose ps
```

### docker-compose.yml

Key structure:

```yaml
services:
  nginx:
    # Web server configuration
  wordpress:
    # Application configuration
  mariadb:
    # Database configuration

volumes:
  mariadb_data:
  wordpress_data:

networks:
  inception_net:
    driver: bridge
```

---

## Secrets Management

### .env File Structure

The `.env` file contains sensitive information. **Never commit this to Git.**

#### Create .env from template:

```bash
# Copy the example file
cp .env.example .env

# Edit with your values
nano .env
```

#### Required .env Variables:

```bash
# Domain Configuration
DOMAIN_NAME=ael-gady.42.fr

# Database Configuration
DB_NAME=wordpress
DB_ROOT_PASSWORD=your_secure_root_password_here
DB_USER=wp_user
DB_PASSWORD=your_secure_db_password_here

# WordPress Configuration
WP_TITLE=My Website
WP_ADMIN_USER=admin
WP_ADMIN_PASSWORD=your_secure_admin_password_here
WP_ADMIN_EMAIL=admin@your-domain.com
WP_USER=user
WP_PASSWORD=user_password_here
WP_USER_EMAIL=user@your-domain.com

# FTP Configuration (if using bonus)
FTP_USER=ftp_user
FTP_PASSWORD=ftp_password_here

# Redis Configuration (if using bonus)
REDIS_HOST=redis
REDIS_PORT=6379

# Volumes Path
VOLUMES_PATH=/home/ael-gady/data
```

### Best Practices for Secrets


---

## Building and Launching

### First-Time Build

```bash
# Navigate to project root
cd inception

# Build all images and start containers
make

# Or manually:
docker-compose up -d --build
```

### Verify Build Success

```bash
# Check all services are running
docker-compose ps

# Output should show:
# NAME              STATUS
# nginx             Up 2 minutes
# wordpress         Up 3 minutes
# mariadb           Up 4 minutes
```

### Subsequent Launches

```bash
# If only stopping/starting (no changes):
docker-compose up -d

# If you made changes to Dockerfile or config:
docker-compose up -d --build

# Force rebuild all images:
docker-compose build --no-cache
docker-compose up -d
```

### Building Individual Services

```bash
# Build only one service
docker-compose build nginx
docker-compose build wordpress
docker-compose build mariadb

# Build and start one service
docker-compose up -d --build nginx
```

---

## Container Management

### View Container Information

```bash
# List running containers
docker-compose ps

# List all containers (including stopped)
docker-compose ps -a

# View detailed container info
docker inspect inception_nginx_1

# View container configuration
docker inspect -f '{{json .Config}}' inception_nginx_1 | jq
```

### Execute Commands in Containers

```bash
# Open interactive bash shell in container
docker-compose exec nginx /bin/bash
docker-compose exec wordpress /bin/bash
docker-compose exec mariadb /bin/bash

# Execute single command
docker-compose exec wordpress whoami
docker-compose exec mariadb mysql -u root -p$DB_ROOT_PASSWORD -e "SHOW DATABASES;"
```

### View Container Logs

```bash
# View recent logs
docker-compose logs nginx
docker-compose logs wordpress
docker-compose logs mariadb

# Follow logs in real-time (Ctrl+C to exit)
docker-compose logs -f nginx
docker-compose logs -f --tail=50 wordpress

# View logs since specific time
docker-compose logs --since 2024-01-01T00:00:00 mariadb
```

### Container Lifecycle

```bash
# Start containers
docker-compose start

# Stop containers (keeps them, preserves data)
docker-compose stop

# Restart containers
docker-compose restart

# Pause containers (freeze state)
docker-compose pause

# Unpause containers
docker-compose unpause

# Remove containers (but keep volumes)
docker-compose down

# Remove containers and volumes (careful!)
docker-compose down -v

# Remove everything (images, containers, volumes, networks)
docker-compose down -v --rmi all
```

### Accessing Container Shells

```bash
# Nginx container
docker-compose exec nginx sh
# or
docker-compose exec nginx bash

# WordPress container (with PHP)
docker-compose exec wordpress bash
# Check PHP version
docker-compose exec wordpress php -v
# Test PHP configuration
docker-compose exec wordpress php -m

# MariaDB container
docker-compose exec mariadb bash
# Connect to database directly
docker-compose exec mariadb mysql -u root -p$DB_ROOT_PASSWORD
```

### Container Resource Monitoring

```bash
# Real-time resource usage
docker stats

# Specific container stats
docker stats inception_nginx_1

# Container with less frequent updates
docker stats --no-stream
```

---

## Volume Management

### Understanding Volumes in Inception

The project uses two main volumes for data persistence:

```yaml
volumes:
  mariadb_volume:      # Stores database files
    driver: local
  wordpress_volume:    # Stores WordPress files
    driver: local
```

### Volume Locations

**On Linux:**
```bash
# Default location
/var/lib/docker/volumes/

# Find specific volume
sudo ls -la /var/lib/docker/volumes/srcs_wordpress_data/_data/
sudo ls -la /var/lib/docker/volumes/srcs_mariadb_data/_data/
```

**On macOS (Docker Desktop):**
```bash
# Volumes are stored in the Docker VM
# Access via Docker CLI instead of directly

# List all volumes
docker volume ls

# Inspect volume
docker volume inspect inception_mariadb_volume
```

### Volume Commands

```bash
# List all volumes
docker volume ls

# Inspect a volume
docker volume inspect srcs_wordpress_data

# View volume size and location
docker volume inspect srcs_mariadb_data --format '{{.Mountpoint}}'

# Remove a volume (CAREFUL - deletes data)
docker volume rm srcs_wordpress_data

# Prune unused volumes
docker volume prune

# Copy files from volume to host
docker run --rm -v srcs_wordpress_data:/volume -v /tmp:/backup \
  alpine cp -r /volume /backup/wordpress_backup
```

### Backup Volumes

```bash
# Create backup of database volume
docker run --rm -v srcs_mariadb_data:/dbdata \
  -v /backup/path:/backup \
  alpine tar czf /backup/mariadb_backup.tar.gz -C / dbdata

# Create backup of WordPress volume
docker run --rm -v srcs_wordpress_data:/wpdata \
  -v /backup/path:/backup \
  alpine tar czf /backup/wordpress_backup.tar.gz -C / wpdata

# Restore from backup (careful!)
docker run --rm -v srcs_mariadb_data:/dbdata \
  -v /backup/path:/backup \
  alpine tar xzf /backup/mariadb_backup.tar.gz -C /
```

### Clean Up Volumes

```bash
# Remove all stopped containers and unused volumes
docker-compose down -v

# Remove specific volume
docker volume rm inception_mariadb_volume

# Remove all volumes (DESTRUCTIVE)
docker volume prune -f
```

---

## Data Persistence

### How Data Persists in Inception

#### 1. **Database (MariaDB)**

- **Location**: `srcs_mariadb_data` Docker volume
- **Mount Point in Container**: `/var/lib/mysql`
- **Files**:
  ```
  /var/lib/mysql/
  ├── wordpress/          # WordPress database
  ├── mysql/              # System tables
  ├── performance_schema/
  └── information_schema/
  ```
- **Persistence**: Data survives container restart, but lost if volume is deleted
- **Backup Strategy**:
  ```bash
  docker-compose exec mariadb \
    mysqldump -u root -p$DB_ROOT_PASSWORD wordpress > backup.sql
  ```

#### 2. **WordPress Files**

- **Location**: `srcs_wordpress_data` Docker volume
- **Mount Point in Container**: `/var/www/html`
- **Contains**:
  ```
  /var/www/html/
  ├── wp-admin/           # Admin interface
  ├── wp-content/         # Themes, plugins, uploads
  ├── wp-includes/        # Core files
  ├── wp-config.php       # Configuration
  ├── index.php           # Entry point
  └── .htaccess           # Rewrite rules
  ```
- **Persistence**: Files survive container restart
- **Uploads**: Stored in `/var/www/html/wp-content/uploads/`

#### 3. **Configuration Files**

- **Nginx Config**: Built into image (in Dockerfile)
  ```
  /etc/nginx/conf.d/
  ```
- **PHP-FPM Config**: Built into image
  ```
  /etc/php/fpm/pool.d/
  ```
- **MariaDB Config**: Built into image
  ```
  /etc/mysql/my.cnf
  ```

### Data Persistence During Operations

#### Container Restart
```bash
# Data persists through restart
docker-compose restart

# Verify data is still there
docker-compose exec wordpress ls /var/www/html/wp-content/
```

#### Image Rebuild
```bash
# Data persists when rebuilding images (volumes are not removed)
docker-compose up -d --build

# Verify data still exists
docker-compose logs wordpress | grep "WordPress database"
```

#### Container Removal
```bash
# Remove containers but keep volumes (data persists)
docker-compose down

# Start again - data is restored
docker-compose up -d
```

#### Volume Deletion (Data Loss)
```bash
# CAREFUL: This deletes data
docker-compose down -v

# Data is now gone - recovery only possible from backups
```

### Checking Data Persistence

```bash
# Check WordPress files exist
docker-compose exec wordpress ls -la /var/www/html/wp-content/uploads/

# Check database tables exist
docker-compose exec mariadb mysql -u root -p$DB_ROOT_PASSWORD wordpress \
  -e "SHOW TABLES;"

# Check file counts
docker-compose exec wordpress find /var/www/html -type f | wc -l

# Check database size
docker-compose exec mariadb du -sh /var/lib/mysql/
```

---

## Development Workflow

### Creating a Development Environment

```bash
# 1. Clone the repository
git clone https://your-repo.git
cd inception

# 2. Create .env file with your values
# (Copy the example from README.md or create from scratch)
nano .env

# 3. Navigate to srcs and build
cd srcs
docker compose build

# 4. Start the project
docker compose up -d

# 5. Verify everything is running
docker compose ps
```

### Making Configuration Changes

#### Changing Nginx Configuration

```bash
# 1. Edit the configuration
nano srcs/requirements/nginx/conf/nginx.conf

# 2. Rebuild Nginx image
docker-compose -f srcs/docker-compose.yml build --no-cache nginx

# 3. Restart Nginx
docker-compose -f srcs/docker-compose.yml up -d --force-recreate nginx

# 4. Verify changes
docker-compose -f srcs/docker-compose.yml logs -f nginx
```

#### Changing WordPress Configuration

```bash
# 1. Edit wp-config.php template (in Dockerfile or entrypoint script)
nano srcs/requirements/wordpress/tools/wp_setup.sh

# 2. Rebuild WordPress image
docker-compose -f srcs/docker-compose.yml build --no-cache wordpress

# 3. Restart WordPress
docker-compose -f srcs/docker-compose.yml up -d --force-recreate wordpress

# 4. Verify changes
docker-compose -f srcs/docker-compose.yml logs -f wordpress
```

#### Changing Database Schema

```bash
# 1. Connect to database
docker-compose -f srcs/docker-compose.yml exec mariadb mysql -u root -p$DB_ROOT_PASSWORD

# 2. Make changes (e.g., add user)
# > CREATE USER 'newuser'@'%' IDENTIFIED BY 'password';
# > GRANT ALL PRIVILEGES ON wordpress.* TO 'newuser'@'%';
# > FLUSH PRIVILEGES;
# > EXIT;

# 3. Changes persist in volume
```

### Testing and Validation

```bash
# Test Nginx
curl -k https://ael-gady.42.fr/

# Test PHP
docker-compose -f srcs/docker-compose.yml exec wordpress php -r "phpinfo();"

# Test Database
docker-compose -f srcs/docker-compose.yml exec wordpress mysql -h mariadb -u wp_user \
  -p$DB_PASSWORD -e "SELECT 1;"

# Test WordPress installation
curl -k https://ael-gady.42.fr/wp-json/wp/v2/posts
```

### Common Development Tasks

```bash
# Clear WordPress cache
docker-compose -f srcs/docker-compose.yml exec wordpress wp cache flush --allow-root

# Clear Redis cache (if using Redis bonus)
docker-compose -f srcs/docker-compose.yml exec redis redis-cli FLUSHALL

# Create WordPress user
docker-compose -f srcs/docker-compose.yml exec wordpress wp user create testuser test@example.com \
  --role=subscriber --user_pass=password --allow-root

# Export database
docker-compose -f srcs/docker-compose.yml exec mariadb mysqldump -u root -p$DB_ROOT_PASSWORD \
  wordpress > backup.sql

# Import database
docker-compose -f srcs/docker-compose.yml exec -T mariadb mysql -u root -p$DB_ROOT_PASSWORD \
  wordpress < backup.sql

# View WordPress configuration
docker-compose -f srcs/docker-compose.yml exec wordpress cat /var/www/html/wp-config.php
```

---

## Debugging

**Note:** For all `docker-compose` commands below, either:
- Navigate to `srcs/` directory first: `cd srcs/` and run commands without `-f` flag, or
- Run from project root with `-f srcs/docker-compose.yml` flag

### Debugging Container Startup Issues

```bash
# 1. Check startup logs immediately
docker-compose -f srcs/docker-compose.yml logs nginx
docker-compose -f srcs/docker-compose.yml logs wordpress
docker-compose -f srcs/docker-compose.yml logs mariadb

# 2. Check for errors
docker-compose -f srcs/docker-compose.yml logs | grep -i error

# 3. Inspect container details
docker-compose -f srcs/docker-compose.yml ps -a

# 4. Check resource issues
docker stats --no-stream
```

### Debugging Nginx Issues

```bash
# Access Nginx container
docker-compose -f srcs/docker-compose.yml exec nginx sh

# Check Nginx configuration syntax
nginx -t

# View Nginx configuration
cat /etc/nginx/conf.d/default.conf

# Test Nginx connectivity
netstat -tlnp | grep nginx

# Check Nginx process
ps aux | grep nginx

# Reload Nginx config
nginx -s reload
```

### Debugging PHP/WordPress Issues

```bash
# Access WordPress container
docker-compose -f srcs/docker-compose.yml exec wordpress bash

# Check PHP version and extensions
php -v
php -m

# Enable PHP error reporting
echo "display_errors = On" > /usr/local/etc/php-fpm.d/debug.conf
# Then reload PHP-FPM

# Check PHP-FPM status
ps aux | grep php-fpm

# View WordPress error log
tail -f /var/www/html/wp-content/debug.log

# Check file permissions
ls -la /var/www/html/
```

### Debugging Database Issues

```bash
# Access MariaDB container
docker-compose -f srcs/docker-compose.yml exec mariadb bash

# Connect to database
mysql -u root -p$DB_ROOT_PASSWORD

# Show databases
SHOW DATABASES;

# Use WordPress database
USE wordpress;

# Show tables
SHOW TABLES;

# Check WordPress users
SELECT ID, user_login, user_email FROM wp_users;

# Check database size
SELECT table_schema AS database_name, SUM(data_length + index_length) / 1024 / 1024 AS size_mb FROM information_schema.tables GROUP BY table_schema;

# Check current processes
SHOW PROCESSLIST;

# Exit database
EXIT;
```

### Network and Connectivity Debugging

```bash
# Test DNS resolution
docker-compose -f srcs/docker-compose.yml exec wordpress nslookup mariadb

# Test TCP connectivity
docker-compose -f srcs/docker-compose.yml exec wordpress nc -zv mariadb 3306

# Check network
docker network inspect inception_net

# Test from host
docker exec inception_nginx_1 curl -k https://localhost/

# Check firewall (if on Linux)
sudo ufw status
```

### Memory and Performance Debugging

```bash
# Monitor memory usage
docker stats --no-stream

# Check if containers are OOMKilled
docker inspect wordpress | grep -A 5 OOMKilled

# View system resource limits
docker inspect wordpress | grep -A 10 "MemoryLimit"

# Top processes in container
docker-compose -f srcs/docker-compose.yml exec wordpress top -bn 1

# Disk usage
docker-compose -f srcs/docker-compose.yml exec wordpress du -sh /var/www/html/
docker-compose -f srcs/docker-compose.yml exec mariadb du -sh /var/lib/mysql/
```

### Network Port Debugging

```bash
# Check listening ports
netstat -tlnp | grep LISTEN

# On macOS
lsof -i -P -n | grep LISTEN

# Check specific port
lsof -i :443
lsof -i :80
lsof -i :3306

# Check Docker port mappings
docker port nginx
```

---

## Project Structure Explained

### Dockerfile Organization

Each service has its own Dockerfile:

**nginx/Dockerfile:**
```dockerfile
FROM alpine:3.22    # or debian:bullseye
RUN apk add nginx     # Install Nginx
COPY conf/ /etc/nginx/conf.d/
EXPOSE 443
CMD ["nginx", "-g", "daemon off;"]
```

**wordpress/Dockerfile:**
```dockerfile
FROM alpine:3.22
RUN apk add php php-fpm php-mysql
COPY tools/entrypoint.sh /
RUN chmod +x /entrypoint.sh
EXPOSE 9000
ENTRYPOINT ["/entrypoint.sh"]
```

**mariadb/Dockerfile:**
```dockerfile
FROM alpine:3.22
RUN apk add mariadb
COPY tools/entrypoint.sh /
RUN chmod +x /entrypoint.sh
EXPOSE 3306
ENTRYPOINT ["/entrypoint.sh"]
```

### Entrypoint Scripts

Each service has an entrypoint script for initialization:

```bash
# WordPress entrypoint
srcs/wordpress/tools/entrypoint.sh
# - Downloads WordPress
# - Configures wp-config.php
# - Initializes database connection
# - Starts PHP-FPM

# MariaDB entrypoint
srcs/mariadb/tools/entrypoint.sh
# - Initializes database
# - Creates users and databases
# - Runs initialization scripts
# - Starts MariaDB daemon

# Nginx
# Usually starts directly with CMD
```

### Volume Mount Points

```yaml
services:
  nginx:
    volumes:
      - wordpress_volume:/var/www/html
      
  wordpress:
    volumes:
      - wordpress_volume:/var/www/html
      
  mariadb:
    volumes:
      - mariadb_volume:/var/lib/mysql
```

---

## Quick Reference

### Essential Commands

```bash
# Setup
make              # Full setup
make build        # Build images
make up           # Start containers

# Management
make down         # Stop containers
make restart      # Restart containers
make clean        # Clean everything

# Debugging
make logs         # View logs
make ps           # Show container status

# Database
docker-compose exec mariadb mysql -u root -p$DB_ROOT_PASSWORD
docker-compose exec wordpress wp db cli

# WordPress
docker-compose exec wordpress wp user list
docker-compose exec wordpress wp post list
```

---

**Last Updated**: 2024
**Version**: 1.0
**Status**: Complete