# User Documentation

## Services

This project provides three services:

* **NGINX** - handles HTTPS and receives website requests.
* **WordPress** - provides the website and administration panel.
* **MariaDB** - stores the WordPress database.

Only NGINX is accessible from outside through port `443`.

---

## Start the Project

From the project root, run:

```bash
make
```

Check that the containers are running:

```bash
docker ps
```

You should see:

```text
nginx
wordpress
mariadb
```

---

## Stop the Project

To stop the project:

```bash
make down
```

The persistent WordPress and database data will not be deleted.

To completely remove the project and its data:

```bash
make fclean
```

Use this only when you want to delete all project data.

---

## Access the Website

Open:

```text
https://jmehmy.42.fr
```

The website uses HTTPS on port `443`.

The domain must point to the local machine in `/etc/hosts`:

```text
127.0.0.1 jmehmy.42.fr
```

---

## WordPress Administration

The WordPress administration panel is available at:

```text
https://jmehmy.42.fr/wp-admin
```

Log in with the administrator account created during setup.

The administrator username is:

```text
jmehmy
```

---

## Credentials

Passwords are stored as Docker secrets in:

```text
srcs/secrets/
```

The secret files include passwords for:

* MariaDB root
* MariaDB WordPress user
* WordPress administrator
* WordPress second user

Passwords are not stored in the Dockerfiles or `.env` file.

Do not share or commit these secret files to a public repository.

---

## Check the Services

Check running containers:

```bash
docker ps
```

Check the Docker network:

```bash
docker network ls
```

Check the volumes:

```bash
docker volume ls
```

Check WordPress:

```bash
docker exec wordpress wp core version \
  --path=/var/www/html \
  --allow-root
```

Check MariaDB:

```bash
docker exec mariadb mariadb -uroot -p \
  -e "SHOW DATABASES;"
```

Test the website:

```bash
curl -k -I https://jmehmy.42.fr
```

A successful request should return:

```text
HTTP/1.1 200 OK
```
