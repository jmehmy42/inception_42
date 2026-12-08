NAME = inception
COMPOSE = docker compose -f srcs/docker-compose.yml --env-file srcs/.env

all: up

up:
	@srcs/tools/setup.sh
	@mkdir -p "$(HOME)/data/database" "$(HOME)/data/wordpress"
	@printf "Building and starting ${NAME}...\n"
	@$(COMPOSE) up -d --build

down:
	@printf "Stopping ${NAME}...\n"
	@$(COMPOSE) down
clean:
	@printf "Stopping & removing ${NAME} containers & images...\n"
	@$(COMPOSE) down --rmi all

fclean:
	@printf "Complete cleanup of ${NAME}...\n"
	@$(COMPOSE) down --rmi all --volumes

dclean:
	@printf "Deleting data & password... \n"
	@rm -rf secrets/
	@sudo rm -rf "$(HOME)/data/database" "$(HOME)/data/wordpress"
	@rmdir --ignore-fail-on-non-empty "$(HOME)/data"

re:
	fclean
	@$(MAKE) all

status:
	@printf "Showing all Containers...\n"
	@docker ps -a

images:
	@printf "\n Showing Images...\n"
	@docker image ls
volume:
	@printf "\n Showing Volumes...\n"
	@docker volume ls
network:
	@printf "\n Showing Network...\n"
	@docker network ls

info: status images volume network
	@printf "\n Container status...\n"
	@for container in nginx wordpress mariadb; do \
		if docker container inspect $$container >/dev/null 2>&1; then \
			docker inspect -f '{{.Name}} Status={{.State.Status}} RestartCount={{.RestartCount}}' $$container; \
		else \
			echo "$$container: Container not created"; \
		fi; \
	done

user:
	docker exec wordpress wp user list --path=/var/www/html --allow-root


.PHONY : all up down clean fclean re dclean status images volume network info user
