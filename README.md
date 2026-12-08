*This project has been created as part of the 42 curriculum by jmehmy.*

# Description

Inception is a system administration project from the 42 curriculum. The goal is to learn how Docker works and how to configure and manage different services using Docker Compose.

The project runs inside a Debian virtual machine and uses three Docker containers:

- **NGINX:** Web server that handles HTTPS requests using TLS 1.2 and TLS 1.3.
- **WordPress:** Runs the website using PHP-FPM.
- **MariaDB:** Stores the WordPress database.

Each service has its own Dockerfile and is built using `debian:bookworm` as the base image.

All three containers communicate through a Docker bridge network. Only NGINX is accessible from outside through port 443.

Two Docker volumes are used to keep the website and database data.

## Project Architecture

```text
          Browser
             |
         HTTPS :443
             |
           NGINX
             |
       FastCGI :9000
             |
        WordPress
         PHP-FPM
             |
         TCP :3306
             |
          MariaDB
```

NGINX and WordPress share the website volume. MariaDB uses a separate database volume.

## Docker Design Choices

### Docker Image vs Docker Container

A Docker image is a template containing everything needed to run an application.

A Docker container is an instance of an image.

In this project, each image is built from its own Dockerfile instead of using ready-made service images.

### Docker vs Docker Compose

Docker allows us to build images and run containers individually.

Docker Compose allows us to configure and manage multiple containers using one YAML file.

The Docker images are the same with or without Docker Compose. Compose makes managing services, networks and volumes easier.

### Virtual Machines vs Docker

A virtual machine has its own operating system and kernel.

Docker containers share the host operating system kernel but run in isolated environments.

Containers are usually faster to start and use fewer resources than virtual machines.

In this project, Docker runs inside a Debian virtual machine.

### Secrets vs Environment Variables

Environment variables store normal configuration values, such as database names, usernames and ports.

Secrets store sensitive information, such as passwords and private keys.

In this project:

- `srcs/.env` stores configuration values.
- `secrets/` stores passwords and TLS files.
- `/run/secrets/` provides secret files inside the containers.

The setup script automatically generates these files if they do not exist. They are not committed to Git.

Docker Compose secrets are mounted as files and are not automatically encrypted on the host.

### Docker Network vs Host Network

A Docker bridge network allows containers to communicate using their service names.

Host networking allows a container to directly share the host's network.

This project uses a bridge network called `inception` to keep the services separated from the host network.

NGINX communicates with WordPress, and WordPress communicates with MariaDB through this network.

Only NGINX publishes a port to the host.

### Docker Volumes vs Bind Mounts

Docker volumes store data outside the container so that data is not lost when the container is removed.

A bind mount connects a specific host directory or file to a container.

This project uses named Docker volumes with bind options to store data in specific host directories.

| Volume | Host directory | Container directory |
|---|---|---|
| WordPress | `/home/jmehmy/data/wordpress` | `/var/www/html` |
| MariaDB | `/home/jmehmy/data/database` | `/var/lib/mysql` |

This allows the website and database data to remain available after containers are removed or rebuilt.

### Container Processes

Each service runs in the foreground as PID 1 using `exec`.

All three containers use `restart: on-failure` to restart automatically if their main process fails.

WordPress checks the database connection before starting PHP-FPM. If MariaDB is unavailable after 10 attempts, the script exits with an error.

# Instructions

## Requirements

The following tools must be installed inside the virtual machine:

- Docker
- Docker Compose
- Make
- OpenSSL
- Git

The user must have permission to run Docker commands.

## Setup

Add the domain name to `/etc/hosts`:

```bash
sudo nano /etc/hosts
```

If the browser is running inside the same virtual machine, add:

```text
127.0.0.1 jmehmy.42.fr
```

From the project root, run:

```bash
make
```

This command automatically:

- Generates passwords, TLS files and the `.env` file if needed.
- Creates the persistent data directories.
- Builds the Docker images.
- Creates the network and volumes.
- Starts the three containers.

## Access the Website

Website:

```text
https://jmehmy.42.fr
```

WordPress administration panel:

```text
https://jmehmy.42.fr/wp-admin
```

The browser may show a security warning because the project uses a self-signed TLS certificate.

The project automatically creates two WordPress users:

| Username | Role |
|---|---|
| `jmehmy` | Administrator |
| `alex` | Subscriber |

The passwords are stored in the `secrets/` directory.

## Makefile Commands

| Command | Description |
|---|---|
| `make` | Build and start the project. |
| `make all` | Same as `make`. |
| `make up` | Build and start the containers. |
| `make down` | Stop and remove the containers and project network. |
| `make clean` | Remove containers, network and images. |
| `make fclean` | Remove containers, network, images and Docker volumes. |
| `make dclean` | Delete persistent data and secrets. |
| `make re` | Clean and rebuild the project. |
| `make status` | Show all containers. |
| `make images` | Show Docker images. |
| `make volume` | Show Docker volumes. |
| `make network` | Show Docker networks. |
| `make info` | Show all Docker resources and restart counts. |
| `make user` | Show WordPress users. |

The `make fclean` command removes Docker volume objects but does not delete the data stored in the host directories.

To completely delete the existing website and database and start again:

```bash
make fclean
make dclean
make
```

**Warning:** `make dclean` permanently deletes persistent data, passwords and TLS files. The `.env` file is kept.

## Configuration

The default service ports are defined in `srcs/.env`.

| Variable | Port |
|---|---:|
| `NGINX_PORT` | 443 |
| `WP_PORT` | 9000 |
| `DB_PORT` | 3306 |

The WordPress and MariaDB ports can be changed in the `.env` file.

After changing a port, rebuild and restart the project:

```bash
make fclean
make
```

The existing website and database data are preserved.

## Documentation

- `USER_DOC.md` — Explains how to use and manage the project.
- `DEV_DOC.md` — Explains how to set up, build and develop the project.

# Resources

The following resources were used to learn and understand the project:

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose](https://docs.docker.com/compose/)
- [Docker Networks](https://docs.docker.com/engine/network/)
- [Docker Volumes](https://docs.docker.com/engine/storage/volumes/)
- [Docker Secrets](https://docs.docker.com/compose/how-tos/use-secrets/)
- [NGINX Documentation](https://nginx.org/en/docs/)
- [PHP-FPM Documentation](https://www.php.net/manual/en/install.fpm.php)
- [WordPress Documentation](https://wordpress.org/documentation/)
- [WP-CLI Documentation](https://wp-cli.org/)
- [MariaDB Documentation](https://mariadb.com/docs/)
- [OpenSSL Documentation](https://docs.openssl.org/)
- 42 Inception Subject.

## AI Usage

AI was used as a learning assistant to help me understand Docker, Docker Compose, networks, volumes, secrets and the different services.

AI also helped me understand the project requirements, review configurations, troubleshoot errors, test the project and improve the documentation.
