# USER_DOC.md - User Documentation

## Overview

This documentation is intended for **end users** and **system administrators** who need to understand and manage the Inception infrastructure. This guide explains what services are available, how to start and stop the project, and how to access the various components of the system.


## Services Overview

The Inception stack provides a complete web infrastructure with the following services:

### 1. **Nginx Web Server**
- **Purpose**: Acts as a reverse proxy and serves HTTPS traffic
- **Access**: https://your-domain.com (or https://localhost if configured locally)
- **Ports**: 
  - Port 80 (HTTP) - redirects to HTTPS
  - Port 443 (HTTPS) - secure web traffic
- **Content**: Hosts and forwards requests to WordPress

### 2. **WordPress (PHP-FPM)**
- **Purpose**: Content Management System for website creation and management
- **Access**: https://your-domain.com (main website)
- **Admin Panel**: https://your-domain.com/wp-admin
- **Port**: Internal (9000) - not directly exposed
- **Features**: Blog posts, pages, media management, user management

### 3. **MariaDB Database**
- **Purpose**: Stores all WordPress data (posts, users, comments, settings)
- **Access**: Internal only (not exposed to the internet)
- **Port**: 3306 (internal to Docker network)
- **Data**: All WordPress content is stored in this database

### 4. **Redis Cache (Bonus)**
- **Purpose**: Object caching for WordPress
- **Port**: 6379 (internal)
- **Note**: No direct access — works automatically via WordPress plugin

### 5. **Static Website (Bonus)**
- **Purpose**: Simple HTML website served via Nginx
- **Access**: https://kiarostami.42.fr
- **Content**: Static HTML files

### 6. **Adminer (Bonus)**
- **Purpose**: Web-based database management tool
- **Access**: https://adminer.42.fr
- **Note**: Proxied through Nginx on 443, not a separate port

### 7. **cAdvisor (Bonus)**
- **Purpose**: Container resource monitoring (CPU, memory, disk I/O)
- **Access**: https://cadvisor.ael-gady.42.fr
- **Note**: Proxied through Nginx on 443 (HTTPS); shows all running containers

### FTP Server (Bonus)
- **Purpose**: File transfer for uploading WordPress files
- **Access**: ftp://ael-gady.42.fr:21
- **Ports**: 21 (control), 30000-30009 (passive mode)
- **Root**: `/var/www/html` (shared volume with WordPress)
- **Note**: Uploaded files appear immediately on the website. The FTP user is chrooted to the WordPress root directory.

---

## Getting Started

### Prerequisites

Before using this project, ensure you have:

1. **Docker** installed on your system
2. **Docker Compose** installed
3. A terminal/command line interface
4. Administrator access (may be required for some operations)
5. Your domain configured in the hosts file (if not using real domain)

### Initial Setup

#### Step 1: Navigate to the Project Directory

```bash
cd /path/to/inception
```

#### Step 2: Configure Your Domain

Edit your system's hosts file to map your domain to localhost:

**On Linux/Mac:**
```bash
sudo nano /etc/hosts
```

Add the following line:
```
127.0.0.1 your-domain.com
```

**On Windows:**
Edit `C:\Windows\System32\drivers\etc\hosts` and add:
```
127.0.0.1 your-domain.com
```

#### Step 3: Start the Project

```bash
make
# or
docker-compose up -d
```

The system will take a moment to initialize all services (typically 30-60 seconds).

---

## Accessing Services

### Accessing the Main Website

1. Open your web browser
2. Navigate to: **https://your-domain.com**
3. You should see your WordPress website

**Note**: You may see a security warning about self-signed certificates. This is normal in development environments. Click "Advanced" or "Proceed anyway" to continue.

### Accessing the WordPress Admin Panel

1. Navigate to: **https://your-domain.com/wp-admin**
2. Log in with your admin credentials (see [Credentials Management](#credentials-management))
3. You can now:
	- Create and edit posts
	- Manage pages
	- Upload media
	- Manage users
	- Install plugins and themes
	- Configure website settings

### Accessing FTP (if enabled)

Use an FTP client (FileZilla, WinSCP, etc.):

- **Host/Server**: your-domain.com
- **Port**: 21
- **Username**: [Your FTP username - see credentials below]
- **Password**: [Your FTP password - see credentials below]
- **Connection Type**: Standard (unencrypted) or SFTP if available

**Common FTP paths:**
- WordPress root: `/var/www/html`
- WordPress uploads: `/var/www/html/wp-content/uploads`
- Configuration: `/var/www/html/wp-config.php`

### Accessing the Database (Advanced Users)

If using Adminer (bonus service):

1. Navigate to: **https://adminer.ael-gady.42.fr**
2. Log in with database credentials
3. You can:
	- View databases and tables
	- Execute SQL queries
	- Backup and restore data
	- Manage users and permissions

---

## Credentials Management

### Important Security Notes

⚠️ **CRITICAL**: Keep all credentials secure and never share them publicly:

- Store passwords in a secure password manager
- Never commit `.env` files to version control
- Change default passwords immediately after installation
- Use strong, unique passwords
- Regularly update passwords

### Locating Credentials

All credentials are stored in the `.env` file at the root of the project:

```bash
cat .env
```

### Key Credentials

#### WordPress Admin Account

```
Username: [WP_ADMIN_USER from .env]
Password: [WP_ADMIN_PASSWORD from .env]
Email: [WP_ADMIN_EMAIL from .env]
```

Access at: `https://your-domain.com/wp-admin`

#### WordPress Regular User Account

```
Username: [WP_USER from .env]
Password: [WP_PASSWORD from .env]
Email: [WP_USER_EMAIL from .env]
```

Access at: `https://your-domain.com` and log in in the dashboard

#### Database Credentials

```
Database Name: [DB_NAME from .env]
Database User: [DB_USER from .env]
Database Password: [DB_PASSWORD from .env]
Root Password: [DB_ROOT_PASSWORD from .env]
```

#### FTP Credentials

```
Username: [FTP_USER from .env]
Password: [FTP_PASSWORD from .env]
```

### Changing Credentials

#### Change WordPress Admin Password

1. Log into WordPress admin panel: `https://your-domain.com/wp-admin`
2. Navigate to: Users → Profile
3. Enter a new password
4. Click "Update Profile"

#### Change Database Password

1. Access the database container:
	```bash
	docker exec -it mariadb mysql -u root -p$DB_ROOT_PASSWORD
	```

2. Change the user password:
	```sql
	ALTER USER 'wordpress_user'@'%' IDENTIFIED BY 'new_password';
	FLUSH PRIVILEGES;
	EXIT;
	```

3. Update the `.env` file with the new password
4. Restart containers for changes to take effect

#### Change FTP Password

1. Access the FTP container:
	```bash
	docker exec -it ftp vsftpd_conf
	```

2. Edit the user database
3. Update `.env` file with new password
4. Restart the FTP container

---

## Starting and Stopping the Project

### Starting the Project

**First time startup:**
```bash
make
```

**Subsequent startups:**
```bash
docker-compose up -d
```

Or use:
```bash
make up
```

The `-d` flag runs containers in detached mode (background).

### Stopping the Project

**Stop all containers (keep volumes and data):**
```bash
docker-compose stop
```

Or use:
```bash
make stop
```

**Stop and remove containers (keep volumes and data):**
```bash
docker-compose down
```

Or use:
```bash
make down
```

### Restarting Services

**Restart all services:**
```bash
docker-compose restart
```

**Restart a specific service:**
```bash
docker-compose restart nginx
docker-compose restart wordpress
docker-compose restart mariadb
```

---

## Monitoring Services

### Checking Service Status

**View status of all containers:**
```bash
docker-compose ps
```

Output should show something like:
```
NAME              STATUS
nginx             Up 5 minutes
wordpress         Up 5 minutes
mariadb           Up 5 minutes
```

All services should have status **Up** if running correctly.

### Viewing Logs

**View logs from a specific service:**
```bash
docker-compose logs nginx
docker-compose logs wordpress
docker-compose logs mariadb
```

**Follow logs in real-time:**
```bash
docker-compose logs -f nginx
```

Press `Ctrl+C` to exit log viewing.

### Monitoring Resource Usage

**View CPU and memory usage:**
```bash
docker stats
```

Shows real-time resource consumption for all containers.

### Testing Connectivity

**Test if services are responding:**

```bash
# Test Nginx (web server)
curl -k https://your-domain.com

# Test WordPress
curl -k https://your-domain.com/wp-admin

# Test database from WordPress container
docker-compose exec wordpress mysql -h mariadb -u wordpress_user -p$DB_PASSWORD -e "SHOW DATABASES;"
```

---

## Troubleshooting

### Common Issues and Solutions

#### Issue: Port Already in Use

**Problem**: Error message about ports 80, 443, or 3306 being in use.

**Solution**:
```bash
# Find what's using the port
sudo lsof -i :443

# Stop the conflicting service or use different ports in docker-compose.yml
```

#### Issue: Services Not Starting

**Problem**: `docker-compose up` fails or services exit immediately.

**Solution**:
1. Check logs: `docker-compose logs`
2. Verify `.env` file exists and is correct
3. Ensure sufficient disk space: `df -h`
4. Check Docker daemon is running: `docker ps`

#### Issue: Website Shows Certificate Error

**Problem**: Browser warns about untrusted certificate.

**Reason**: Self-signed certificates are used in development.

**Solution**: 
- This is normal and expected in development environments
- Click "Advanced" → "Proceed to site"
- In production, use Let's Encrypt certificates

#### Issue: Cannot Access WordPress Admin Panel

**Problem**: Login fails or page shows error.

**Solution**:
1. Verify credentials in `.env` file
2. Check if WordPress service is running: `docker-compose logs wordpress`
3. Clear browser cache: Ctrl+Shift+Delete (Windows/Linux) or Cmd+Shift+Delete (Mac)
4. Try incognito/private browsing mode
5. Verify domain is correctly mapped in hosts file

#### Issue: Database Connection Error

**Problem**: WordPress shows "Error establishing a database connection"

**Solution**:
1. Check if MariaDB is running: `docker-compose ps`
2. Verify database credentials in `.env`
3. Check MariaDB logs: `docker-compose logs mariadb`
4. Restart MariaDB: `docker-compose restart mariadb`

#### Issue: FTP Cannot Connect

**Problem**: FTP client fails to connect.

**Solution**:
1. Verify FTP service is running: `docker-compose ps`
2. Check firewall allows port 21
3. Verify FTP credentials in `.env`
4. Try connecting with IP address instead of domain
5. Check FTP logs: `docker-compose logs ftp` (if available)

#### Issue: Slow Performance

**Problem**: Website is slow or unresponsive.

**Solution**:
1. Check system resources: `docker stats`
2. Verify Redis is running (for caching): `docker-compose ps`
3. Check database performance: 
	```bash
	docker-compose exec mariadb mysql -u root -p$DB_ROOT_PASSWORD
	> SHOW PROCESSLIST;
	> EXIT;
	```
4. Review WordPress plugins - disable unused ones
5. Clear WordPress cache if using Redis

### Getting Help

If you encounter issues not covered here:

1. **Check logs**: `docker-compose logs [service-name]`
2. **Review the README.md**: Main project documentation
3. **Check the DEV_DOC.md**: Developer documentation with technical details
4. **Contact your system administrator** or the project maintainer

---

## Best Practices

### Security

- ✅ Use strong passwords (15+ characters with mixed case, numbers, symbols)
- ✅ Enable WordPress two-factor authentication if available
- ✅ Regularly backup your database and files
- ✅ Keep WordPress, plugins, and themes updated
- ❌ Don't expose `.env` file or credentials publicly
- ❌ Don't use self-signed certificates in production

### Maintenance

- **Weekly**: Check service status and logs
- **Monthly**: Review WordPress updates
- **Quarterly**: Perform full system backup
- **As needed**: Update WordPress plugins and themes

### Performance

- Enable Redis caching for better performance
- Optimize images before uploading
- Use lazy loading for media
- Remove unused plugins and themes
- Regularly clean up database spam/trash

---

## Glossary

- **Container**: A lightweight, isolated environment where services run
- **Docker**: Platform for creating and running containers
- **Docker Compose**: Tool for managing multiple containers
- **FTP**: File Transfer Protocol for uploading/downloading files
- **Nginx**: Web server and reverse proxy
- **PHP-FPM**: FastCGI Process Manager for running PHP applications
- **WordPress**: Content Management System
- **MariaDB**: Open-source relational database management system
- **Redis**: In-memory data store used for caching
- **TLS/SSL**: Encryption protocols for secure web communication
- **Domain**: Human-readable address (e.g., example.com)
- **Host File**: System file that maps domain names to IP addresses

---
