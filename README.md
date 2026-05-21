*This project has been created as part of the 42 curriculum by [ael-gady].*

---

## Table of Contents
- [Description](#description)
- [Instructions](#instructions)
- [Project Architecture](#project-architecture)
- [Docker Configuration](#docker-configuration)
- [Resources](#resources)

---

## Description

### Overview

Inception is a system administration project from the 42 curriculum designed to introduce the fundamentals of Docker and containerization. The goal is to build a small, secure, and reproducible infrastructure using Docker Compose, where each service runs in its own dedicated container built from scratch using custom Dockerfiles.
The mandatory part consists of a three-tier web architecture:
NGINX — A high-performance web server and reverse proxy that handles HTTPS termination (TLSv1.2 or TLSv1.3) and serves as the single entry point on port 443.
WordPress + PHP-FPM — The application layer running WordPress via PHP-FPM (FastCGI Process Manager), without any bundled web server.
MariaDB — The database layer for persistent storage of WordPress data, running without nginx.
All services communicate through an isolated Docker bridge network. Persistent data (WordPress files and database) is stored using Docker volumes mapped to the host filesystem. The project emphasizes security best practices, including the use of Docker secrets for credentials and environment variables for configuration.
The bonus part extends this infrastructure with additional services such as Redis (object caching for WordPress), an FTP server (for file access to the WordPress volume), Adminer (database management UI), a static website, and optionally a monitoring service like cAdvisor.

## Instructions

### Prerequisites
Before running this project, ensure you have:
- A Virtual Machine running a Linux distribution (MX-linux recommended)
- Root or sudo privileges
- At least 4GB of RAM and 20GB of disk space
- Docker Engine (version 20.10 or higher)
- Docker Compose (version 1.29 or higher)
- Git
- Make (optional, for using Makefile commands)
- Linux system (Debian/Ubuntu/ MX-linux)

### Installation

#### 1. Clone the Repository
```bash
git clone <repository-url>
cd inception
```

#### 2. Configure your domain name in /etc/hosts:
```bash
sudo echo "127.0.0.1 ael-gady.42.fr adminer.ael-gady.42.fr static.ael-gady.42.fr" >> /etc/hosts
```

#### 3. Environment Configuration
Create a `.env` file at the root of the project with the following variables:
```bash
DOMAIN_NAME=ael-gady.42.fr

# Database
MYSQL_DATABASE=wordpress
MYSQL_USER=wp_user

DB_NAME=wordpress
DB_USER=wp_user
DB_PASS=wp_password123
DB_HOST=mariadb

# WordPress Admin
WP_ADMIN=ael-gady
WP_ADMIN_PASS=password1337
WP_ADMIN_EMAIL=abdoelgadiri@gmail.com

# WordPress Second User
WP_USER=secondUser
WP_USER_PASS=another_password1337
WP_USER_EMAIL=seconduser1337@gmail.com

REDIS_HOST=redis
REDIS_PORT=6379
```

#### 4. Build and Start Services
```bash
# Using Docker Compose directly
docker-compose up -d --build

# Or using Makefile (if provided)
| Command              | Description                                  |
| -------------------- | -------------------------------------------- |
| `make` or `make all` | Build images and start all containers        |
| `make build`         | Build all Docker images                      |
| `make up`            | Start containers in detached mode            |
| `make down`          | Stop and remove containers                   |
| `make start`         | Start existing containers                    |
| `make clean`         | Remove containers, images, and prune system  |
| `make fclean`        | Full cleanup including volumes and host data |
| `make re`            | Rebuild everything from scratch              |
| `make logs`          | View container logs                          |

```

#### 5. Verify Installation
```bash
# Check all services are running
docker-compose ps

# View logs for a specific service
docker-compose logs -f nginx
docker-compose logs -f mariadb
docker-compose logs -f wordpress
docker-compose logs -f [Bonus-service]
```

#### 6. Access the Application
- **WordPress** : https://ael-gady.42.fr
- **Adminer (Database Manager)** : https://adminer.ael-gady.42.fr
- **Static Site** : https://static.ael-gady.42.fr
- **cAdvisor (Container Manager)** : https://cadvisor.ael-gady.42.fr
- **FTP Server** : ftp://ael-gady.42.fr:21

### Compilation & Building

#### Building the Images
```bash
# Build all services
docker-compose build

# Build a specific service
docker-compose build nginx
docker-compose build wordpress
docker-compose build mariadb
```

#### Managing Containers
```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# Restart services
docker-compose restart

# View resource usage
docker stats
```

#### Debug Commands
```bash
# Inspect container configuration
docker inspect <container-name>

# Execute commands inside container
docker exec -it <container-name> /bin/bash

# Check network connectivity
docker-compose exec wordpress ping mariadb
```

---

### Default Credentials

All passwords of DB are stored in `./secrets/` directory:
- Database User: `wp_user` / see `secrets/db_password.txt`
- Database Root: see `secrets/db_root_password.txt`
- FTP User: `ftpuser` / see `secrets/ftp_pass.txt`

### Network Architecture
```
┌─────────────┐     HTTPS (443)      ┌─────────────┐
│   Browser   │ ───────────────────> │    NGINX    │
└─────────────┘                      └──────┬──────┘
                                            │
                    ┌───────────────────────┼───────────────────────┐
                    │                       │                       │
                    ▼                       ▼                       ▼
            ┌─────────────┐         ┌─────────────┐         ┌─────────────┐
            │   Static    │         │  WordPress  │         │   Adminer   │
            │   Website   │         │  + PHP-FPM  │         │   (Bonus)   │
            │   (Bonus)   │         └──────┬──────┘         └─────────────┘
            └─────────────┘                │
                                           │ FastCGI (9000)
                                           ▼
                                    ┌─────────────┐
                                    │   MariaDB   │
                                    │   (3306)    │
                                    └─────────────┘
                                           ▲
                                           │ Object Cache
                                    ┌─────────────┐
                                    │    Redis    │
                                    │   (Bonus)   │
                                    └─────────────┘
```

---

## Docker Configuration

### Docker vs Virtual Machines

The core difference is:
```
VMs virtualize HARDWARE
Containers virtualize the OPERATING SYSTEM
```
Each VM has: its own kernel, its own init system, its own filesystem, its own full OS

#### Virtual Machine
```
Hardware
 └── Hypervisor
      ├── VM 1
      │    ├── Guest OS
      │    ├── Libs
      │    └── App
      ├── VM 2
      │    ├── Guest OS
      │    ├── Libs
      │    └── App
```
#### Docker / Containers
Containers SHARE: the same host kernel, kernel scheduler, memory manager, device drivers
=> Each container only gets isolated views. (eg: Docker, containerd, Podman)
```
Host Linux Kernel
 ├── Container 1
 │    ├── App
 │    ├── Libs
 │    └── Minimal userspace
 ├── Container 2
 │    ├── App
 │    ├── Libs
```

**Recommendation**: Docker is preferred for this project as it provides process-level isolation while maintaining efficiency and portability.

### Secrets vs Environment Variables

Environment variables are a common way to provide configuration values to applications and containers. They store data as key-value pairs directly inside the process environment, making them simple and convenient for things like ports, usernames, or application settings. However, they are not ideal for sensitive information because environment variables can sometimes be exposed through logs, debugging tools, process inspection, or container metadata. In containerized environments such as Docker, using environment variables for passwords or API keys may unintentionally increase the risk of credential leakage.

Secrets are designed specifically to handle sensitive data more securely. Instead of storing credentials directly in the process environment, secret-management systems expose them as protected files that applications can read only when needed. In Docker, secrets are typically mounted inside the container under /run/secrets/, reducing their visibility and limiting accidental exposure. This approach improves security by separating confidential data from general application configuration while still allowing containers and services to access the credentials they require.

### Docker Network vs Host Network
In containerized environments such as Docker, networking defines how containers communicate with each other and with the outside world. By default, Docker creates isolated virtual networks (bridge networks) where each container gets its own internal IP address. This isolation allows containers to communicate securely through service names instead of real machine interfaces, while keeping them separated from the host system and other networks. This model improves security, avoids port conflicts, and makes multi-container applications easier to manage.

The host network mode, on the other hand, removes this isolation and makes the container share the host machine’s network stack directly. In this mode, the container does not get its own IP address; instead, it uses the host’s IP and ports as if it were running directly on the machine. While this can improve performance and simplify networking in some cases, it reduces isolation and increases the risk of port conflicts or security exposure. Because of this trade-off, bridge networks are the default and recommended approach, while host networking is typically used only in specific low-level or performance-critical scenarios.

**Implementation** (docker-compose.yml):
```yaml
# Docker Network (Recommended)
services:
  nginx:
    networks:
      - inception
  wordpress:
    networks:
      - inception
    depends_on:
      - mariadb

networks:
  inception:
    driver: bridge
```

**Recommendation**: Use custom Docker networks for this project to enable service discovery by name (e.g., `mariadb` instead of IP address) and maintain proper isolation.

### Docker Volumes vs Bind Mounts
In containerized systems such as Docker, both volumes and bind mounts are used to persist data and share files between the host and containers. Volumes are the preferred and managed way to store persistent data. They are created and controlled by Docker itself, stored in Docker’s internal directory, and are independent of the host’s filesystem structure. This makes them more portable, safer, and easier to back up or move between environments without depending on specific host paths.

Bind mounts, on the other hand, directly map a specific directory or file from the host machine into the container. This gives full control over the exact location on the host, which is useful for development or when you need tight integration with host files. However, bind mounts are more fragile because they depend on the host’s filesystem structure and can introduce security or consistency issues. For this reason, volumes are generally recommended for production environments, while bind mounts are often used for local development and testing.

| Aspect | Docker Volumes | Bind Mounts |
|--------|----------------|------------|
| **Management** | Docker-managed | User-managed |
| **Storage Location** | `/var/lib/docker/volumes/` | Any host location |
| **Persistence** | Survives container deletion | Depends on host directory |
| **Performance** | Optimized for containers | Variable, depends on source |
| **Data Sharing** | Between containers | Between host and containers |
| **Permissions** | Automatic handling | Manual management |
| **Backup** | Easier with Docker API | Using standard tools |

**Implementation** (docker-compose.yml):
```yaml
# Docker Volumes (Recommended for databases)
services:
  mariadb:
    volumes:
      - mariadb_volume:/var/lib/mysql
  wordpress:
    volumes:
      - wordpress_volume:/var/www/html

volumes:
  mariadb_volume:
    driver: local
  wordpress_volume:
    driver: local

# Bind Mounts (for development, careful with production)
services:
  nginx:
    volumes:
      - ./src/nginx/conf:/etc/nginx/conf.d
      - ./src/nginx/ssl:/etc/nginx/ssl
```

**Recommendation**:
- Use **Docker Volumes** for database and persistent application data (production-safe)
- Use **Bind Mounts** for configuration files that need frequent updates or for development
- Ensure bind mount paths exist before container startup

## Resources

### Docker & Containerization
- [Docker Official Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Play with Docker - Interactive Tutorials](https://www.docker.com/play-with-docker)

### Nginx
- [Nginx Official Documentation](https://nginx.org/en/docs/)
- [Nginx Configuration Primer](https://nginx.org/en/docs/beginners_guide.html)
- [Let's Encrypt - Free SSL Certificates](https://letsencrypt.org/)

### WordPress & PHP
- [WordPress Documentation](https://wordpress.org/support/article/how-wordpress-works/)
- [PHP-FPM Documentation](https://www.php.net/manual/en/install.fpm.php)
- [WordPress in Docker - Best Practices](https://developer.wordpress.org/plugins/wordpress-org/)

### Database Administration
- [MariaDB Official Documentation](https://mariadb.com/kb/en/documentation/)
- [MySQL / MariaDB Administration](https://dev.mysql.com/doc/)
- [Database Security Best Practices](https://owasp.org/www-project-secure-coding-practices-quick-reference-guide/)

### System Administration & Security
- [OWASP Secure Coding Practices](https://owasp.org/)
- [Linux System Administration Guide](https://linux.die.net/man/)
- [SSL/TLS Best Practices](https://www.ssl.com/article/ssl-tls-best-practices/)

### Useful Tools & References
- [Docker Hub - Container Registry](https://hub.docker.com/)
- [Dockerhub Official Images](https://hub.docker.com/search?type=image&image_filter=official)
- [42 Cursus - Inception Subject](https://cdn.intra.42.fr/pdf/pdf/get/inception_en.pdf)

---

## AI Usage Documentation
AI tools were used in this project for the following tasks:
**Learning & Deep Understanding**: AI provided sample exercises and problems outside the Inception scope to build foundational knowledge. These exercises helped understand how Alpine Linux works as a system administrator — package management (apk), service initialization, user management, file permissions, and process isolation. This broader context made the Docker container internals more intuitive.
**Shell Script Validation:** AI helped review and validate setup scripts (`setup.sh` files) for potential issues, security concerns, and compliance with best practices.

**Knowledge Development Framework:** AI was also used to simplify and clarify difficult concepts related to containerization and operating systems. Complex topics such as namespaces, cgroups, image layers, union filesystems, process isolation, and virtualization trade-offs were explained in a more accessible way.

In addition, it helped identify useful learning resources including official documentation, technical articles, books, and research materials. The objective was not only to learn commands or configuration syntax, but to understand the reasoning behind architectural and system design decisions.

**Debugging Assistance:** When encountering issues with container networking, health checks, and service dependencies, AI provided suggestions for troubleshooting approaches.

**Security Review:** AI helped identify potential security vulnerabilities in configurations, such as exposed ports, weak permissions, and insecure default settings.
