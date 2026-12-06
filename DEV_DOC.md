# Developer Documentation

## Prerequisites

Before starting the project, install:

* Docker
* Docker Compose
* Make

Check the installation:

```bash
docker --version
docker compose version
make --version
```

---

## Project Setup

Clone the repository and enter the project:

```bash
git clone <repository-url>
cd inception
```

The project uses the following main files:

```text
Makefile
srcs/docker-compose.yml
srcs/.env
srcs/requirements/
srcs/secrets/
```

### Environment Variables

The `.env` file is located at:

```text
srcs/.env
```

It contains configuration such as:

```text
DOMAIN_NAME
DB_NAME
DB_USER
DATA_PATH
WP_TITLE
WP_ADMIN_USER
WP_ADMIN_EMAIL
```

Passwords are not stored in `.env`.

### Secrets

Passwords and TLS files are stored in:

```text
srcs/secrets/
```

The secret files include:

```text
db_password.txt
db_root_password.txt
wp_admin_password.txt
wp_user_password.txt
jmehmy.42.fr.crt
jmehmy.42.fr.key
```

Secret files must not be committed to a public Git repository.

---

## Build and Launch

From the project root:

```bash
make
```

The Makefile creates the required data directories, builds the Docker images and starts the containers.

Docker Compose can also be used directly:

```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build
```

Check the containers:

```bash
docker ps
```

---

## Makefile Commands

Start and build the project:

```bash
make
```

Stop the containers:

```bash
make down
```

Remove containers and project images:

```bash
make clean
```

Remove everything including persistent data:

```bash
make fclean
```

Clean and rebuild:

```bash
make re
```

`make fclean` deletes the WordPress and MariaDB data, so it should only be used when a fresh installation is needed.

---

## Docker Commands

List running containers:

```bash
docker ps
```

List all containers:

```bash
docker ps -a
```

List images:

```bash
docker images
```

List volumes:

```bash
docker volume ls
```

List networks:

```bash
docker network ls
```

Check the Compose project:

```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env ps
```

View container logs:

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

Open a shell inside a container when needed:

```bash
docker exec -it wordpress bash
```

---

## Volumes and Persistent Data

The project uses two Docker named volumes:

```text
srcs_db-volume
srcs_wordpress-volume
```

The data is stored on the host at:

```text
/home/jmehmy/data/database
/home/jmehmy/data/wordpress
```

### Database data

```text
srcs_db-volume
        ↓
/home/jmehmy/data/database
```

### WordPress files

```text
srcs_wordpress-volume
        ↓
/home/jmehmy/data/wordpress
```

The data remains after:

```bash
make down
```

or recreating the containers.

Do not use `make fclean` if the persistent data needs to be kept.

---

## Rebuilding the Project

To rebuild the images without deleting the persistent data:

```bash
make down
make
```

The existing volumes are reused, so the WordPress installation and database remain available.

For a completely fresh installation:

```bash
make fclean
make
```

This deletes the existing persistent data and creates everything again from the beginning.

---

## Project Architecture

The project has three containers:

```text
NGINX
  |
  | HTTPS :443
  |
WORDPRESS + PHP-FPM
  |
  | MariaDB :3306
  |
MARIADB
```

All containers are connected through the Docker network:

```text
inception
```

Only NGINX exposes a port to the host:

```text
443:443
```

WordPress and MariaDB communicate internally through the Docker network.
