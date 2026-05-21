.PHONY: all build up down clean fclean re logs ps help bonus

COMPOSE_FILE = srcs/docker-compose.yml
SECRETS_DIR = secrets
ENV_FILE = srcs/.env

DC = docker compose -f $(COMPOSE_FILE)

# ===== MAIN TARGETS =====

all: secrets up

bonus: secrets
	$(DC) -f $(COMPOSE_FILE) up -d --build

# ===== SECRETS =====

secrets: $(SECRETS_DIR)/db_password.txt $(SECRETS_DIR)/db_root_password.txt \
         $(SECRETS_DIR)/wp_admin_password.txt $(SECRETS_DIR)/wp_user_password.txt \
         $(SECRETS_DIR)/ftp_user.txt $(SECRETS_DIR)/ftp_password.txt

$(SECRETS_DIR)/db_password.txt:
	@mkdir -p $(SECRETS_DIR)
	@grep -w 'DB_PASS' $(ENV_FILE) | cut -d= -f2 > $@

$(SECRETS_DIR)/db_root_password.txt:
	@mkdir -p $(SECRETS_DIR)
	@grep -w 'MYSQL_ROOT_PASSWORD' $(ENV_FILE) | cut -d= -f2 > $@

$(SECRETS_DIR)/wp_admin_password.txt:
	@mkdir -p $(SECRETS_DIR)
	@grep -w 'WP_ADMIN_PASSWORD' $(ENV_FILE) | cut -d= -f2 > $@

$(SECRETS_DIR)/wp_user_password.txt:
	@mkdir -p $(SECRETS_DIR)
	@grep -w 'WP_USER_PASSWORD' $(ENV_FILE) | cut -d= -f2 > $@

$(SECRETS_DIR)/ftp_user.txt:
	@mkdir -p $(SECRETS_DIR)
	@echo "ftpuser" > $@

$(SECRETS_DIR)/ftp_password.txt:
	@mkdir -p $(SECRETS_DIR)
	@echo "ftppass123" > $@

# ===== BUILD & RUN =====

build: secrets
	$(DC) build --no-cache

up: secrets
	$(DC) up -d --build

down:
	$(DC) down

# ===== CLEAN =====

clean: down
	docker rmi -f $$(docker images -q) 2>/dev/null || true

fclean: down
	docker rmi -f $$(docker images -q) 2>/dev/null || true
	docker volume rm $$(docker volume ls -q | grep "srcs_") 2>/dev/null || true
	docker network rm $$(docker network ls -q | grep "srcs_") 2>/dev/null || true
	rm -rf $(SECRETS_DIR)

re: fclean all

# ===== UTILS =====

logs:
	$(DC) logs -f

ps:
	$(DC) ps

help:
	@echo "Targets:"
	@echo "  all     - Create secrets and start all containers (mandatory + bonus)"
	@echo "  bonus   - Start all containers including bonus services"
	@echo "  build   - Build all images with --no-cache"
	@echo "  up      - Start containers"
	@echo "  down    - Stop containers"
	@echo "  clean   - Remove all images"
	@echo "  fclean  - Full clean: images, volumes, networks, secrets"
	@echo "  re      - Full rebuild from scratch"
	@echo "  logs    - Follow container logs"
	@echo "  ps      - Show running containers"