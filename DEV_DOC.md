# Developer Documentation

## 1. Prerequisites

Run the project inside a Debian virtual machine.

Install the following tools:

- Docker
- Docker Compose
- Make
- Git
- OpenSSL

Make sure Docker is running and your user has permission to use Docker commands.

Internet access is needed to build the images.

## 2. Project Setup

Clone the repository:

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
            └── conf/nginx.conf
            └── tools/nginxscript.sh
            └── Dockfile
        ├── wordpress/
            └── /conf/www.conf
            └── /tools/wp-config-create.sh
            └── Dockfile
        └── mariadb/
            └── conf/50-server.cnf
            └── tools/create_db.sh
            └── Dockfile
```

Each service directory contains its own Dockerfile, configuration file and startup script.

The `setup.sh` script creates the `.env` file and secrets automatically if they do not exist.

### Environment Variables

The `srcs/.env` file contains the project settings.

| Variable | Default value |
|---|---|
| `DOMAIN_NAME` | jmehmy.42.fr |
| `NGINX_PORT` | 443 |
| `WP_PORT` | 9000 |
| `DB_PORT` | 3306 |
| `DB_NAME` | wordpress |
| `DB_USER` | wpuser |
| `DATA_PATH` | ${HOME}/data |
| `WP_ADMIN_USER` | jmehmy |

It also contains the website title and administrator email.

### Secrets

Passwords and TLS files are stored in the `secrets/` directory.

```text
db_password.txt
db_root_password.txt
wp_admin_password.txt
wp_user_password.txt
jmehmy.42.fr.crt
jmehmy.42.fr.key
```

Docker Compose makes the required secrets available inside each container at `/run/secrets/`.

Passwords are not stored in the `.env` file.

Never commit the `.env` file or secrets to Git. Keep the existing secrets when keeping the existing database.

## 3. Build and Start

From the project root, run:

```bash
make
```

This command:

- Runs the setup script.
- Creates the configuration and secrets if missing.
- Creates the data directories.
- Builds the Docker images.
- Creates the network and volumes.
- Starts all three containers.

If the browser runs inside the virtual machine, add the following line to `/etc/hosts`:

```text
127.0.0.1 jmehmy.42.fr
```

If the browser runs on another machine, use the IP address that allows it to reach the virtual machine.

Open the website:

```text
https://jmehmy.42.fr
```

A security warning may appear because the project uses a self-signed TLS certificate.

## 4. Project Management

### Makefile Commands

| Command | Description |
|---|---|
| `make` | Set up, build and start the project. |
| `make all` | Same as `make`. |
| `make up` | Build and start the project. |
| `make down` | Stop and remove containers and network. |
| `make clean` | Also remove the Docker images. |
| `make fclean` | Also remove the Docker volumes. |
| `make dclean` | Delete saved data and secrets. |
| `make status` | Show all containers. |
| `make images` | Show Docker images. |
| `make volume` | Show Docker volumes. |
| `make network` | Show Docker networks. |
| `make info` | Show all Docker resources and restart counts. |
| `make user` | Show WordPress users. |

### Docker Commands

Check container logs:

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

Open a shell inside a container:

```bash
docker exec -it wordpress sh
```

Connect to MariaDB:

```bash
docker exec -it mariadb mariadb -u root -p
```

Use the password stored in `cat secrets/db_root_password.txt; echo`.

Check the database:

```sql
SHOW DATABASES;
USE wordpress;
SHOW TABLES;
EXIT;
```

### Docker Compose

Check the project containers:

```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env ps
```

Build and start directly with Docker Compose:

```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build
```

The setup script and data directories must be prepared before running this command.

## 5. Volumes and Persistent Data

The project uses two named Docker volumes with the local driver and custom storage options.

| Volume | Host directory | Container directory |
|---|---|---|
| `srcs_db-volume` | `/home/jmehmy/data/database` | `/var/lib/mysql` |
| `srcs_wordpress-volume` | `/home/jmehmy/data/wordpress` | `/var/www/html` |

NGINX and WordPress share the WordPress volume. MariaDB uses the database volume.

To inspect the volumes:

```bash
docker volume inspect srcs_db-volume
docker volume inspect srcs_wordpress-volume
```

The data is kept when containers are stopped, removed or rebuilt. It is also kept after restarting the virtual machine.

### Rebuild Without Deleting Data

```bash
make fclean
make
```

The existing website, database and secrets are reused.

### Fresh Installation

```bash
make fclean
make dclean
make
```

This deletes the existing website, database and secrets. New passwords and TLS files are generated.

The `.env` file is kept.

**Warning:** Always stop the containers before running `make dclean`. This command permanently deletes saved data and secrets.

## 6. Change a Service Port

The service ports are configured in `srcs/.env`.

```bash
nano srcs/.env
```

For example, change the WordPress port:

```text
WP_PORT=9001
```

Or change the MariaDB port:

```text
DB_PORT=3307
```

Rebuild and restart:

```bash
make down
make
```

The startup scripts use the new port values to update the connections between services.

Check the project:

```bash
make info
make user
curl -k -I https://jmehmy.42.fr
```

Keep `NGINX_PORT=443` to follow the mandatory project requirements.

## 7. Test Automatic Container Restart

All containers use the restart: on-failure policy. This means Docker automatically restarts a container if its main process crashes.

Check the restart policy:

```bash
docker inspect -f '{{.Name}} {{.HostConfig.RestartPolicy.Name}}' nginx wordpress mariadb
```

Check the current restart count:

```bash
docker inspect -f '{{.RestartCount}}' nginx
```

After NGINX has been running for at least 10 seconds, simulate a crash by killing its main process:

```bash
sudo kill -KILL "$(docker inspect -f '{{.State.Pid}}' nginx)"
```

Wait a few seconds and check the container:

```bash
docker ps
```

Check the status and restart count:

```bash
docker inspect -f 'Status={{.State.Status}} RestartCount={{.RestartCount}}' nginx
```

Expected result:
- NGINX is running again.
- The restart count has increased.
- The website is still accessible after recovery.

Check the website:

```bash
curl -k -I https://jmehmy.42.fr
```

Warning: This test temporarily stops NGINX. Only perform it in the testing virtual machine.

## 8. Test WordPress Connection to MariaDB

WordPress connects to MariaDB through the Docker network using the database user wpuser.

Connect to MariaDB from inside the WordPress container:

```bash
docker exec -it wordpress mariadb -h mariadb -P 3306 -u wpuser -p wordpress
```

Enter the password stored in:

```bash
cat secrets/db_password.txt; echo
```

Test the database connection:

```sql
SHOW DATABASES;
SHOW TABLES;
SELECT ID, user_login, user_email FROM wp_users;
EXIT;
```
