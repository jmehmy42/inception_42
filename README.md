*This project has been created as part of the 42 curriculum by jmehmy.*

# Description

## Project description

Inception is a Docker project from the 42 curriculum. The main goal of this project is to learn how to create and manage different services using Docker and Docker Compose.

In this project, I created a small web infrastructure with three Docker containers:

* **NGINX** - works as the entry point and handles HTTPS.
* **WordPress + PHP-FPM** - runs the WordPress website.
* **MariaDB** - stores the WordPress database.

The containers communicate with each other through a Docker bridge network.

The only container accessible from outside is NGINX through port **443**. WordPress and MariaDB are only available inside the Docker network.

The project also uses two persistent Docker volumes:

* One volume for the MariaDB database.
* One volume for the WordPress website files.

The persistent data is stored on the host inside:

```text
/home/jmehmy/data/database
/home/jmehmy/data/wordpress
```

The domain used for this project is:

```text
jmehmy.42.fr
```

## Project goal

The main goal is to understand:

* Docker images and containers
* Docker Compose
* Docker networks
* Docker volumes
* Docker secrets
* Environment variables
* NGINX and HTTPS
* PHP-FPM
* WordPress
* MariaDB
* Persistent data
* How different services communicate with each other

---

# Project Structure

The main project structure is:

```text
.
├── Makefile
├── README.md
└── srcs
    ├── .env
    ├── docker-compose.yml
    ├── requirements
    │   ├── nginx
    │   │   ├── Dockerfile
    │   │   ├── conf
    │   │   │   └── nginx.conf
    │   │   └── tools
    │   ├── wordpress
    │   │   ├── Dockerfile
    │   │   ├── conf
    │   │   │   └── www.conf
    │   │   └── tools
    │   └── mariadb
    │       ├── Dockerfile
    │       └── tools
    └── secrets
        ├── db_password.txt
        ├── db_root_password.txt
        ├── wp_admin_password.txt
        ├── wp_user_password.txt
        ├── jmehmy.42.fr.crt
        └── jmehmy.42.fr.key
```

The `Dockerfile` of each service is used to build its own Docker image.

The `docker-compose.yml` file connects all the services together.

The `.env` file contains configuration values which are not secrets.

The `secrets` directory contains passwords and TLS files used by the containers.

---

# Instructions

## Requirements

Before starting the project, Docker and Docker Compose must be installed.

The project should be run inside the 42 virtual machine.

Check Docker:

```bash
docker --version
```

Check Docker Compose:

```bash
docker compose version
```

## Domain configuration

The domain must point to the local machine.

For this project:

```text
jmehmy.42.fr
```

The `/etc/hosts` file can be configured with:

```text
127.0.0.1 jmehmy.42.fr
```

The exact IP can be different depending on where Docker is running.

## Build and start the project

From the project root:

```bash
make
```

This will:

1. Create the data directories.
2. Build the three Docker images.
3. Create the Docker network.
4. Create the Docker volumes.
5. Start the containers.

Check the containers:

```bash
docker ps
```

Expected containers:

```text
nginx
wordpress
mariadb
```

## Stop the project

```bash
make down
```

This stops and removes the containers, but the persistent data remains.

## Clean containers and images

```bash
make clean
```

This removes the project containers and locally built images.

## Complete cleanup

```bash
make fclean
```

This removes:

* containers
* project images
* Docker volumes
* WordPress data
* MariaDB data

This means that `make fclean` should only be used when a completely fresh installation is wanted.

## Rebuild everything

```bash
make re
```

This performs a complete cleanup and then builds the project again.

---

# Services

## NGINX

NGINX is the only public entry point.

It listens on:

```text
443
```

It uses HTTPS with:

```text
TLSv1.2
TLSv1.3
```

NGINX receives the HTTPS request and sends PHP requests to the WordPress container.

NGINX does not contain WordPress or MariaDB.

## WordPress

The WordPress container contains:

* WordPress
* PHP
* PHP-FPM
* PHP extensions needed by WordPress
* WP-CLI

PHP-FPM listens on:

```text
9000
```

Port 9000 is not exposed to the host. It is only available inside the Docker network.

## MariaDB

MariaDB is used as the database for WordPress.

MariaDB listens on:

```text
3306
```

This port is also only available inside the Docker network.

The database contains two WordPress users:

* `jmehmy` - administrator
* `alex` - subscriber

The administrator username does not contain `admin` or `administrator`.

---

# Docker Design

The project uses three separate containers instead of putting everything in one container.

```text
                    HTTPS
                     :443
                       |
                       v
                +-------------+
                |    NGINX    |
                +-------------+
                       |
                    :9000
                       |
                       v
                +-------------+
                |  WORDPRESS  |
                |  PHP-FPM    |
                +-------------+
                       |
                    :3306
                       |
                       v
                +-------------+
                |   MARIADB   |
                +-------------+

              Docker bridge network
```

Only NGINX has a published port:

```text
443:443
```

WordPress and MariaDB communicate internally through the Docker network.

---

# Main Design Choices

## Why Docker?

Docker makes it possible to run each service in its own isolated container.

For example:

* NGINX has its own container.
* WordPress has its own container.
* MariaDB has its own container.

This makes the project easier to manage and keeps each service focused on one job.

Each service also has its own Dockerfile, so the images are built by this project instead of directly using a ready-made application image.

---

# Virtual Machine vs Docker

A virtual machine creates a complete virtual computer. It normally has its own operating system, kernel, memory and other resources.

Docker containers are lighter. They share the host operating system kernel but keep applications separated from each other.

For example:

```text
Virtual Machine:

Host
 |
 +-- VM
      |
      +-- Operating System
      +-- NGINX
      +-- WordPress
      +-- MariaDB
```

With Docker:

```text
Host
 |
 +-- NGINX container
 +-- WordPress container
 +-- MariaDB container
```

Docker containers usually start faster and use fewer resources than full virtual machines.

For this project, Docker is useful because each service can run separately while still communicating through a Docker network.

---

# Secrets vs Environment Variables

Environment variables are useful for normal configuration values.

For example:

```text
DOMAIN_NAME=jmehmy.42.fr
DB_NAME=wordpress
DB_USER=wpuser
```

These values are stored in the `.env` file.

Passwords are different because they are sensitive information.

For passwords, this project uses Docker secrets.

For example:

```text
db_password.txt
db_root_password.txt
wp_admin_password.txt
wp_user_password.txt
```

The main difference is:

* **Environment variables** → normal configuration.
* **Docker secrets** → sensitive information such as passwords.

I used secrets for passwords so that passwords are not written directly inside the Dockerfiles or `.env` file.

---

# Docker Network vs Host Network

A Docker network allows containers to communicate with each other using their container names.

This project uses a Docker bridge network:

```text
inception
```

For example, WordPress can connect to MariaDB using:

```text
mariadb:3306
```

The containers do not need to use the host network.

With host networking, a container uses the host's network directly. This gives less network isolation and is not needed for this project.

Docker networking is better here because only NGINX needs to be accessible from outside.

---

# Docker Volumes vs Bind Mounts

Docker volumes are used to keep data even when containers are removed.

This project has two named Docker volumes:

```text
srcs_db-volume
srcs_wordpress-volume
```

One stores the MariaDB data and the other stores the WordPress files.

The data is stored under:

```text
/home/jmehmy/data/database
/home/jmehmy/data/wordpress
```

A bind mount directly maps a normal host directory to a container.

A Docker volume is managed by Docker.

For this project, named volumes are used because persistent storage is required and the subject specifically asks for Docker named volumes.

---

# Persistent Data

The project has two persistent storages.

### Database

```text
srcs_db-volume
        |
        v
/home/jmehmy/data/database
```

### WordPress files

```text
srcs_wordpress-volume
        |
        v
/home/jmehmy/data/wordpress
```

This means the data does not disappear when the containers are stopped and recreated.

For example, after recreating the containers, the WordPress users are still available because the database and WordPress files are stored persistently.

---

# Security

Some basic security choices used in this project are:

* HTTPS is used through NGINX.
* Only TLS 1.2 and TLS 1.3 are enabled.
* Only port 443 is exposed to the host.
* WordPress port 9000 is internal.
* MariaDB port 3306 is internal.
* Passwords are stored using Docker secrets.
* Passwords are not written in Dockerfiles.
* The administrator username does not contain `admin`.
* Containers communicate through a private Docker network.

---

# Resources

The following resources were useful while working on this project:

* Docker documentation:
  https://docs.docker.com/

* Docker Compose documentation:
  https://docs.docker.com/compose/

* Docker volumes:
  https://docs.docker.com/engine/storage/volumes/

* Docker networking:
  https://docs.docker.com/engine/network/

* Docker secrets:
  https://docs.docker.com/engine/swarm/secrets/

* NGINX documentation:
  https://nginx.org/en/docs/

* PHP-FPM documentation:
  https://www.php.net/manual/en/install.fpm.php

* WordPress documentation:
  https://wordpress.org/documentation/

* WP-CLI documentation:
  https://wp-cli.org/

* MariaDB documentation:
  https://mariadb.com/docs/

* TLS documentation:
  https://developer.mozilla.org/en-US/docs/Web/Security/Transport_Layer_Security

I also used the 42 Inception subject as the main reference for the project requirements.

---

# AI Usage

I used AI mainly as a learning and debugging assistant during this project.
It helped me understand Docker, Docker Compose, networks, volumes, secrets, NGINX, PHP-FPM and WordPress. I also used it to debug configuration and errors and to check my project against the Inception requirements.

---

# Useful Commands

Check running containers:

```bash
docker ps
```

Check all containers:

```bash
docker ps -a
```

Check images:

```bash
docker images
```

Check volumes:

```bash
docker volume ls
```

Check networks:

```bash
docker network ls
```

Check project containers:

```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env ps
```

Check WordPress users:

```bash
docker exec wordpress wp user list \
  --path=/var/www/html \
  --allow-root
```

Check WordPress version:

```bash
docker exec wordpress wp core version \
  --path=/var/www/html \
  --allow-root
```

Check MariaDB databases:

```bash
docker exec mariadb mariadb -uroot -p \
  -e "SHOW DATABASES;"
```

Test HTTPS:

```bash
curl -k -I https://jmehmy.42.fr
```

---

# Conclusion

This project helped me understand how different services can work together using Docker.

Instead of putting NGINX, WordPress and MariaDB in one container, each service has its own container. They communicate through a Docker network, while persistent data is stored using Docker named volumes.

The final infrastructure has:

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

Only NGINX is accessible from outside, and the WordPress and database data remain persistent.
