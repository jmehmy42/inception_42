NAME = inception
COMPOSE = docker compose -f srcs/docker-compose.yml --env-file srcs/.env

all:
	@srcs/tools/setup.sh
	@mkdir -p "$(HOME)/data/database" "$(HOME)/data/wordpress"
	@printf "Building and starting ${NAME}...\n"
	@$(COMPOSE) up -d --build

down:
	@printf "Stopping ${NAME}...\n"
	@$(COMPOSE) down

clean:
	@printf "Stopping & removing ${NAME} containers & images...\n"
	@$(COMPOSE) down --rmi local

fclean:
	@printf "Complete cleanup of ${NAME}...\n"
	@$(COMPOSE) down --rmi local --volumes

dclean:
	@printf "Deleting data & password... \n"
	@rm -rf secrets/
	@sudo rm -rf "$(HOME)/data/database" "$(HOME)/data/wordpress"
	@rmdir "$(HOME)/data"

re: fclean all

status:
	@printf "\n========== CONTAINERS ==========\n"
	@docker ps -a

images:
	@printf "\n========== IMAGES ==========\n"
	@docker images

resources:
	@printf "\n========== CONTAINERS ==========\n"
	@docker ps -a
	@printf "\n========== IMAGES ==========\n"
	@docker images
	@printf "\n========== VOLUMES ==========\n"
	@docker volume ls
	@printf "\n========== NETWORKS ==========\n"
	@docker network ls
	@printf "\n========== CONTAINER HEALTH ==========\n"
	@docker inspect -f '{{.Name}} Status={{.State.Status}} RestartCount={{.RestartCount}}' nginx wordpress mariadb

.PHONY : all down clean fclean re dclean status images resources
