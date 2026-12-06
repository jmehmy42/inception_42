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
	@$(COMPOSE) down --rmi all

fclean:
	@printf "Complete cleanup of ${NAME}...\n"
	@$(COMPOSE) down --rmi all --volumes

dclean:
	@printf "Deleting data & password... \n"
	@rm -rf secrets/
	@rm -f srcs/.env
	@sudo rm -rf "$(HOME)/data/database" "$(HOME)/data/wordpress"
	@rmdir --ignore-fail-on-non-empty "$(HOME)/data"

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
	@for container in nginx wordpress mariadb; do \
		if docker container inspect $$container >/dev/null 2>&1; then \
			docker inspect -f '{{.Name}} Status={{.State.Status}} RestartCount={{.RestartCount}}' $$container; \
		else \
			echo "$$container: Container not created"; \
		fi; \
	done

user:
	docker exec wordpress wp user list --path=/var/www/html --allow-root

wipe:
	@printf "Wiping ALL docker data...\n"
	-@docker stop $$(docker ps -qa) 2>/dev/null
	-@docker rm $$(docker ps -qa) 2>/dev/null
	-@docker rmi -f $$(docker images -qa) 2>/dev/null
	-@docker volume rm $$(docker volume ls -q) 2>/dev/null
	-@docker network rm $$(docker network ls -q) 2>/dev/null

check:
	@printf "== structure ==\n"
	@test -d srcs && echo "OK: srcs/ at root" || echo "FAIL: no srcs/"
	@test -f Makefile && echo "OK: Makefile at root" || echo "FAIL: no Makefile"
	@printf "== compose ==\n"
	@grep -nE "network_mode:\s*host|network:\s*host|links:" srcs/docker-compose.yml \
		&& echo "FAIL: host network or links" || echo "OK: no host/links"
	@grep -n "networks:" srcs/docker-compose.yml >/dev/null \
		&& echo "OK: networks present" || echo "FAIL: no networks"
	@printf "== --link ==\n"
	@grep -rn -e "--link" srcs/ \
		&& echo "FAIL: --link found" || echo "OK: no --link"
	@printf "== Dockerfiles: base image ==\n"
	@grep -rn "^FROM" srcs/requirements/*/Dockerfile
	@printf "== Dockerfiles: ENTRYPOINT/CMD (read these) ==\n"
	@grep -rnE "ENTRYPOINT|CMD" srcs/requirements/*/Dockerfile
	@grep -rnE "tail -f|&\s*$$|ENTRYPOINT \[\"(ba)?sh\"\]" srcs/requirements \
		&& echo "WARN: check lines above" || echo "OK: no obvious background cmds"
	@printf "== scripts: infinite loops ==\n"
	@grep -rnE "sleep infinity|tail -f|while true|while :" srcs/ \
		&& echo "FAIL: infinite loop pattern" || echo "OK: no infinite loops"

.PHONY : all down clean fclean re dclean status images resources wipe check user
