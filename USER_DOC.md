# User Documentation

## 1. Services

This project provides three services:

- **NGINX:** Receives HTTPS requests and serves the website.
- **WordPress:** Manages the website, pages, posts and users.
- **MariaDB:** Stores the website database.

Each service runs in its own Docker container. Only NGINX is accessible from outside through port 443.

## 2. Start and Stop the Project

From the project root, run:

```bash
make
```

This creates the required files, passwords and TLS certificate if missing, builds the Docker images and starts the containers.

To stop the project:

```bash
make down
```

The website and database data are kept.

To start the project again, run `make`.

Other useful commands:

| Command | Description |
|---|---|
| `make up` | Build and start the project. |
| `make down` | Stop and remove the containers and network. |
| `make clean` | Also remove the Docker images. |
| `make fclean` | Also remove the Docker volumes. |
| `make dclean` | Delete saved data and secrets. |

## 3. Access the Website

If the browser is running inside the virtual machine, add the following line to `/etc/hosts`:

```text
127.0.0.1 jmehmy.42.fr
```

If using another machine, use the IP address that allows it to reach the virtual machine.

Open the website:

```text
https://jmehmy.42.fr
```

Open the WordPress administration panel:

```text
https://jmehmy.42.fr/wp-admin
```

The browser may show a security warning because the project uses a self-signed TLS certificate. This is expected for this local project.

Two WordPress users are created automatically:

| Username | Role |
|---|---|
| `jmehmy` | Administrator |
| `alex` | Subscriber |

The administrator can manage the website. The subscriber can log in and leave comments when comments are enabled.

## 4. Credentials

Passwords are automatically generated and stored in the `secrets/` directory.

| File | Purpose |
|---|---|
| `db_root_password.txt` | MariaDB root password |
| `db_password.txt` | Database user password |
| `wp_admin_password.txt` | WordPress administrator password |
| `wp_user_password.txt` | WordPress subscriber password |

To view the administrator password:

```bash
cat secrets/wp_admin_password.txt
```

To view the subscriber password:

```bash
cat secrets/wp_user_password.txt
```

Keep passwords private and never commit them to Git.

WordPress passwords can be changed through the WordPress administration panel. Update the corresponding local password files as well.

Changing or deleting a secret file alone does not change an existing account password.

## 5. Check the Services

To check the containers:

```bash
make status
```

All three containers should be running:

- `nginx`
- `wordpress`
- `mariadb`

To check all Docker resources and container restart counts:

```bash
make info
```

To check WordPress users:

```bash
make user
```

To check the website:

```bash
curl -k -I https://jmehmy.42.fr
```

The website should normally return `HTTP/1.1 200 OK`.

If a service is not working, check its logs:

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

## 6. Saved Data

The website and database data are stored in:

```text
/home/jmehmy/data/wordpress
/home/jmehmy/data/database
```

The data is kept even when the containers are stopped, removed or rebuilt. It is also kept after restarting the virtual machine.

To rebuild the project without deleting saved data:

```bash
make fclean
make
```

To delete all saved data and start a fresh installation:

```bash
make fclean
make dclean
make
```
make dclean` permanently deletes the website files, database data, passwords and TLS files. Always stop the containers before using this command.
