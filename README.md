# Домашнее задание: Работа с данными (DDL/DML)

## Задание 1

### 1.1. Поднять чистый инстанс MySQL 8.0+ в Docker

Поднят контейнер `mysql-sakila` (образ `mysql:8.0`, порт `3306`).

```bash
docker compose up -d
```

Конфигурация — в файле `docker-compose.yml`.

---

### 1.2. Создать учётную запись sys_temp

```sql
CREATE USER 'sys_temp'@'%' IDENTIFIED BY 'password';
```

---

### 1.3. Список пользователей в базе данных

```sql
SELECT user, host, plugin, account_locked, password_expired
FROM mysql.user
ORDER BY user, host;
```

![Список пользователей](screens/1.3-users-list.png)

---

### 1.4. Выдать все права пользователю sys_temp

```sql
GRANT ALL PRIVILEGES ON *.* TO 'sys_temp'@'%' WITH GRANT OPTION;
FLUSH PRIVILEGES;
```

---

### 1.5. Список прав пользователя sys_temp

```sql
SHOW GRANTS FOR 'sys_temp'@'%';
```

![Права пользователя sys_temp](screens/1.5-grants-list.png)

---

### 1.6. Переподключение от имени sys_temp, смена аутентификации

```sql
ALTER USER 'sys_temp'@'%' IDENTIFIED WITH mysql_native_password BY 'password';
FLUSH PRIVILEGES;
```

Подключение:

```
Host:     127.0.0.1
Port:     3306
Database: sakila
User:     sys_temp
Password: password
```

---

### 1.7. Восстановление дампа sakila-db

```bash
docker exec -i mysql-sakila mysql -u sys_temp -ppassword sakila < sakila-db/sakila-schema.sql
docker exec -i mysql-sakila mysql -u sys_temp -ppassword sakila < sakila-db/sakila-data.sql
```

Проверка: 23 таблицы, 1000 фильмов, 599 клиентов.

---

### 1.8. ER-диаграмма базы данных sakila

![ER-диаграмма](screens/ER.png)

---

## Все SQL-запросы

Полный список запросов:

- `homework.sql` — SQL-скрипт
- `all-queries.txt` — запросы с результатами выполнения

Повторный запуск всего задания:

```bash
./run-homework.sh
```
