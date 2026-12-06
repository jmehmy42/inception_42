# User Documentation

## 1. Services

This project runs a WordPress website using three services:

- **NGINX** - receives HTTPS requests and serves the website.
- **WordPress** - manages the website, pages, posts and users.
- **MariaDB** - stores the website database.

Each service runs in its own Docker container. Only NGINX is accessible from outside through port `443`.

## 2. Start the Project

From the project root, run:

```bash
make
```

This command:

- Creates the required configuration files, passwords and SSL certificate if missing.
- Builds the Docker images.
- Starts all three containers.

## 3. Stop the Project

To stop the project, run:

```bash
make down
```

This stops and removes the containers and network. Website files and database data are kept.

To start again, run `make`.

Other useful commands:

| Command | Description |
|---|---|
| `make clean` | Removes containers, network and project images. |
| `make fclean` | Also removes Docker volumes, but keeps the saved files on the host. |
| `make re` | Cleans and rebuilds the project. |

To delete all saved website data, database data and secrets, run:

```bash
make fclean
make dclean
```

**Warning:** This permanently deletes the saved data and passwords. Use it only when you want a fresh installation.

## 4. Access the Website

Open the following address in your browser:

```text
https://jmehmy.42.fr
```

If you are using a browser inside the virtual machine, add this line to `/etc/hosts`:

```text
127.0.0.1 jmehmy.42.fr
```

If you use a browser on another machine, use the IP address that reaches the virtual machine's HTTPS service instead.

The website uses HTTPS with TLS 1.2 or TLS 1.3.

The browser may show a warning because the certificate is self-signed. For this local project, you can accept the warning after checking the certificate.

## 5. WordPress Administration

Open:

```text
https://jmehmy.42.fr/wp-admin
```

Two WordPress users are created during the first installation:

| Username | Role |
|---|---|
| `jmehmy` | Administrator |
| `alex` | Subscriber |

The administrator can manage pages, posts, settings and users. The subscriber has limited permissions.

## 6. Credentials

Passwords are automatically generated during setup and stored in the `secrets/` folder at the project root.

| File | Purpose |
|---|---|
| `db_root_password.txt` | MariaDB root password |
| `db_password.txt` | WordPress database user password |
| `wp_admin_password.txt` | WordPress administrator password |
| `wp_user_password.txt` | WordPress subscriber password |

To find the administrator password:

```bash
cat secrets/wp_admin_password.txt
```

To find the subscriber password:

```bash
cat secrets/wp_user_password.txt
```

Keep these files private. Never commit them to Git.

Do not change or delete password files alone after installation, because the saved accounts may still use the old passwords.

Change WordPress passwords through the administration panel and keep the corresponding local records updated.

## 7. Check the Services

Check running containers:

```bash
docker ps
```

All three containers should be running:

- `nginx`
- `wordpress`
- `mariadb`

Check all containers, images, volumes, networks and container status:

```bash
make resources
```

Check the website:

```bash
curl -k -I https://jmehmy.42.fr
```

A working website should normally return:

```text
HTTP/1.1 200 OK
```

If a service is not working, check its logs:

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

## 8. Saved Data

Website files and database data are stored on the virtual machine in:

```text
/home/jmehmy/data/wordpress
/home/jmehmy/data/database
```

The data is kept when the containers are stopped, removed or rebuilt.

It is also kept after restarting the virtual machine.
