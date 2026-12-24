# Simple Space
Workspace with web-server, php, mariadb, node

## 1. Install project
*Note: for the work, you must have git installed*

Clone the repository

`git clone https://github.com/lifestealer86/apache-php-mysql-node`

## 2. Project settings
*Note: settings are in .env file*

| Argument | Description                                                                                                                  |
| -----|------------------------------------------------------------------------------------------------------------------------------|
| USER_LOGIN | User login. Used to set the owner of the files in the container, access via ssh, as a database access login (default: admin) |
| USER_PASSWORD | User password. Used to access via ssh and db (default: admin)                                                                |
| DB_NAME | Database name for the created user (default: db)                                                                                          |
| USER_DB_PASSWORD | Database administrator password (administrator login - root)                                                                 |
| SSH_PORT | Ssh port (default: 22)                                                                                                       |
| WEB_PORT | Web-server port (default: 8080)                                                                                              |
| SERVER_NAME | Server hostname (default: localhost)                                                                                         |
| LARAVEL11 | Install Laravel 11 (default false)                                                                                           |
| LARAVEL12 | Install Laravel 12 (default false)                                                                                           |
| LARAVEL13 | Install Laravel 13 (default false)                                                                                           |
| YII2 | Install Yii 2 (default false)                                                                                                |
| YII3 | Install Yii 3 (default false)                                                                                                |
| VUE | Flag for the need to install the framework (default false)                                                                   |
| REACT | Flag for the need to install the framework (default false)                                                                   |
| ANGULAR | Flag for the need to install the framework (default false)                                                                   |

### One framework at a time
Only **one** framework flag may be set to `true`. If you enable more than one, the build fails with an error and the container will not start:
```
ERROR: Only one framework can be selected at a time.
       Frameworks enabled: 2
       Set only one of LARAVEL11, LARAVEL12, LARAVEL13, YII2, YII3, VUE, REACT, ANGULAR to 'true'.
```
| LARAVEL12_VERSION | Laravel 12 version constraint for composer, e.g. `12.*` (empty = latest stable) |
| LARAVEL13_VERSION | Laravel 13 version constraint for composer, e.g. `13.*` (empty = latest stable) |
| YII2_VERSION | Yii 2 version constraint for composer, e.g. `2.0.*` (empty = latest stable) |
| YII3_VERSION | Yii 3 version constraint for composer, e.g. `3.*` (empty = latest stable) |

## 2. Run project
*Note: for the project to work, you must have docker and docker-compose installed*
*Note: Run inside the project directory*

`docker-compose up -d`
or
`podman-compose up -d`

### Images
All images are pulled from `docker.io` explicitly (`docker.io/library/mariadb:12.2`, `docker.io/phpmyadmin/phpmyadmin`, `docker.io/library/nginx:1.19.6-alpine`), so the stack builds identically under Docker and Podman.

### Framework versions
Framework versions are controlled in `.env`. A version constraint such as `11.*` installs the latest matching release on Packagist — leave the variable empty to always get the absolute latest stable version without rebuilding the Dockerfile.

Frameworks are installed into `/var/www` inside the `web` container:
- `laravel11`, `laravel12`, `laravel13` — `composer create-project laravel/laravel`
- `yii2` — `composer create-project yiisoft/yii2-app-basic`
- `yi3` — `composer create-project yiisoft/app`

### Automatic sync into the container without rebuild
`./data/html` is bind-mounted to `/var/www/html`, so changes to files on the host appear in the container immediately — no `docker-compose build` needed. Restart (`docker-compose restart web`) is enough after toggling framework flags.

## PS Based on original image by https://github.com/jurapro/apache-php-mysql-node