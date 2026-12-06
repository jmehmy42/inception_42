# Developer Documentation

## 1. Prerequisites

Run this project inside a Linux virtual machine.

Install the following tools:

* Docker
* Docker Compose
* Make
* Git
* OpenSSL

Check the installation:

```bash
docker --version
docker compose version
make --version
git --version
openssl version
```

Make sure Docker is running and your user has permission
to use it. Internet access is needed to build the images.

---

## 2. Project Setup

Clone the repository and enter the project directory:

```bash
git clone <repository-url> inception
cd inception
```

### Project Structure

```text
inception/
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
├── secrets/
└── srcs/
    ├── .env
    ├── docker-compose.yml
    ├── tools/
    │   └── setup.sh
    └── requirements/
        ├── nginx/
        ├── wordpress/
        └── mariadb/
```

The `secrets/` directory and `.env` file are created
automatically if they do not exist when running `make`.

### Environment Variables

The `srcs/.env` file contains the project settings.

| Variable | Default value |
| --- | --- |
| DOMAIN_NAME | jmehmy.42.fr |
| NGINX_PORT | 443 |
| WP_PORT | 9000 |
| DB_PORT | 3306 |
| DB_NAME | wordpress |
| DB_USER | wpuser |
| DATA_PATH | ${HOME}/data |
| WP_ADMIN_USER | jmehmy |

It also contains the website title and administrator email.

Passwords are not stored in the `.env` file.

### Secrets

The `secrets/` directory contains:

```text
db_password.txt
db_root_password.txt
wp_admin_password.txt
wp_user_password.txt
jmehmy.42.fr.crt
jmehmy.42.fr.key
```

The setup script automatically generates the passwords
and a self-signed TLS certificate.

Docker makes the required secrets available inside
the containers at:

```text
/run/secrets/
```

Never upload passwords or private keys to Git.

Keep the existing secrets when keeping the existing database.

---

## 3. Build and Start

From the project root, run:

```bash
make
```

This command:

* Runs the setup script.
* Creates the environment file and secrets if missing.
* Creates the data directories.
* Builds the Docker images.
* Starts the three containers.

Check the running containers:

```bash
docker ps
```

Configure `jmehmy.42.fr` in the `/etc/hosts` file of the
machine running the browser.

Use `127.0.0.1` if the browser runs inside the VM,
or the reachable VM IP when accessing it from another machine.

Open the website:

```text
https://jmehmy.42.fr
```

A security warning may appear because the project
uses a self-signed certificate.

---

## 4. Makefile Commands

| Command | Description |
| --- | --- |
| make | Set up, build and start the project. |
| make down | Stop and remove project containers and network. |
| make clean | Stop the project and remove local images. |
| make fclean | Clean the project and remove Docker volumes. |
| make dclean | Delete stored data and secrets. Stop the project first. |
| make re | Run fclean and build again. |
| make status | Show all containers. |
| make images | Show Docker images. |
| make resources | Show Docker resources and container status. |
| make check | Run basic checks on the project files. |
| make wipe | Attempt to remove all Docker resources on the machine. |

**Warning:**

* `make dclean` deletes website files, database data and secrets.
* `make wipe` also affects other Docker projects.

Use these commands carefully.

---

## 5. Useful Docker Commands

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

### Docker Compose

Check the project containers:

```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env ps
```

Build and start the project directly with Docker Compose
after the setup and data directories have been created:

```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build
```

### Container Logs

Check the logs of each container:

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

### Access a Container

Open a shell inside the WordPress container:

```bash
docker exec -it wordpress sh
```

### Access MariaDB

Connect to the database:

```bash
docker exec -it mariadb mariadb -u root -p
```

Enter the password from:

```text
secrets/db_root_password.txt
```

List the databases:

```sql
SHOW DATABASES;
```

Exit MariaDB:

```sql
EXIT;
```

---

## 6. Volumes and Persistent Data

The project uses two named Docker volumes:

```text
srcs_db-volume
srcs_wordpress-volume
```

These volumes store their data in directories on the host.

### MariaDB Data

```text
Docker volume:
srcs_db-volume

Host directory:
/home/jmehmy/data/database

Container directory:
/var/lib/mysql
```

### WordPress Files

```text
Docker volume:
srcs_wordpress-volume

Host directory:
/home/jmehmy/data/wordpress

Container directory:
/var/www/html
```

NGINX and WordPress share the WordPress volume.

MariaDB uses the database volume.

### Inspect Volumes

```bash
docker volume inspect srcs_db-volume
docker volume inspect srcs_wordpress-volume
```

The data remains after:

* Stopping the containers.
* Removing and recreating the containers.
* Running make fclean.
* Rebooting the virtual machine.

The actual data is deleted when running `make dclean`.

---

## 7. Rebuild the Project

### Rebuild Without Deleting Data

```bash
make down
make
```

The existing website files and database are reused.

### Completely Fresh Installation

```bash
make fclean
make dclean
make
```

This deletes the existing website, database and secrets.

New passwords and a new certificate are generated.

The `.env` file is kept.

---

## 8. Project Architecture

The project contains three services:

* NGINX
* WordPress with PHP-FPM
* MariaDB

Each service has its own Dockerfile and container.

All three images are built using `debian:bookworm`.

```text
          Browser
             |
             | HTTPS (443)
             v
           NGINX
             |
             | FastCGI (9000)
             v
     WordPress + PHP-FPM
             |
             | Database connection (3306)
             v
          MariaDB
```

All containers communicate through the Docker bridge
network called `inception`.

Docker Compose normally creates it as:

```text
srcs_inception
```

Only NGINX publishes a port to the host:

```text
443:443
```

WordPress and MariaDB use internal ports.

NGINX supports only TLS 1.2 and TLS 1.3.

All three containers are configured to restart on failure.

---

## 9. Change a Service Port

The service ports are configured in:

```text
srcs/.env
```

Open the file:

```bash
nano srcs/.env
```

For example, change the WordPress port from:

```text
WP_PORT=9000
```

To:

```text
WP_PORT=9001
```

Or change the MariaDB port from:

```text
DB_PORT=3306
```

To:

```text
DB_PORT=3307
```

Use an available port.

The startup scripts and configuration use these variables
to update the internal connections.

Rebuild and restart the project:

```bash
make down
make
```

Check the Docker resources:

```bash
make resources
```

Open the website again to check that everything works.

Keep `NGINX_PORT=443` for the mandatory project requirements.
