#!/bin/bash
# Скрипт выполнения домашнего задания DDL/DML
set -e

cd "$(dirname "$0")"

echo "=== 1.1. Запуск MySQL 8.0 в Docker ==="
docker compose up -d

echo "Ожидание готовности MySQL..."
until docker exec mysql-sakila mysqladmin ping -h localhost -uroot -prootpassword --silent 2>/dev/null; do
  sleep 2
done
echo "MySQL готов."

mkdir -p output

echo ""
echo "=== 1.2. Создание пользователя sys_temp ==="
docker exec mysql-sakila mysql -uroot -prootpassword -e "
CREATE USER IF NOT EXISTS 'sys_temp'@'%' IDENTIFIED BY 'password';
"

echo ""
echo "=== 1.3. Список пользователей ==="
docker exec mysql-sakila mysql -uroot -prootpassword -e "
SELECT user, host, plugin, account_locked, password_expired
FROM mysql.user
ORDER BY user, host;
" | tee output/1.3-users-list.txt

echo ""
echo "=== 1.4. Выдача всех прав sys_temp ==="
docker exec mysql-sakila mysql -uroot -prootpassword -e "
GRANT ALL PRIVILEGES ON *.* TO 'sys_temp'@'%' WITH GRANT OPTION;
FLUSH PRIVILEGES;
"

echo ""
echo "=== 1.5. Права пользователя sys_temp ==="
docker exec mysql-sakila mysql -uroot -prootpassword -e "
SHOW GRANTS FOR 'sys_temp'@'%';
" | tee output/1.5-grants-list.txt

echo ""
echo "=== 1.6. Смена аутентификации на mysql_native_password ==="
docker exec mysql-sakila mysql -uroot -prootpassword -e "
ALTER USER 'sys_temp'@'%' IDENTIFIED WITH mysql_native_password BY 'password';
FLUSH PRIVILEGES;
SELECT user, host, plugin FROM mysql.user WHERE user='sys_temp';
" | tee output/1.6-auth-change.txt

echo ""
echo "=== 1.7. Восстановление дампа sakila от имени sys_temp ==="
docker exec -i mysql-sakila mysql -usys_temp -ppassword sakila < sakila-db/sakila-schema.sql
docker exec -i mysql-sakila mysql -usys_temp -ppassword sakila < sakila-db/sakila-data.sql

echo ""
echo "=== Проверка восстановления ==="
docker exec mysql-sakila mysql -usys_temp -ppassword sakila -e "
SHOW TABLES;
SELECT COUNT(*) AS films FROM film;
SELECT COUNT(*) AS customers FROM customer;
" | tee output/1.7-sakila-verify.txt

echo ""
echo "Готово! Подключение: mysql -h 127.0.0.1 -P 3306 -u sys_temp -ppassword sakila"
