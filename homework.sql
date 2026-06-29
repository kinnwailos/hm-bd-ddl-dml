-- =============================================================================
-- Домашнее задание: Работа с данными (DDL/DML)
-- MySQL 8.0+ в Docker (контейнер mysql-sakila)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1.2. Создание учётной записи sys_temp
-- -----------------------------------------------------------------------------
CREATE USER 'sys_temp'@'%' IDENTIFIED BY 'password';

-- -----------------------------------------------------------------------------
-- 1.3. Список пользователей в базе данных
-- -----------------------------------------------------------------------------
SELECT user, host, plugin, account_locked, password_expired
FROM mysql.user
ORDER BY user, host;

-- -----------------------------------------------------------------------------
-- 1.4. Выдача всех прав пользователю sys_temp
-- -----------------------------------------------------------------------------
GRANT ALL PRIVILEGES ON *.* TO 'sys_temp'@'%' WITH GRANT OPTION;
FLUSH PRIVILEGES;

-- -----------------------------------------------------------------------------
-- 1.5. Список прав пользователя sys_temp
-- -----------------------------------------------------------------------------
SHOW GRANTS FOR 'sys_temp'@'%';

-- Альтернативный запрос через information_schema:
SELECT *
FROM information_schema.user_privileges
WHERE GRANTEE = "'sys_temp'@'%'";

-- -----------------------------------------------------------------------------
-- 1.6. Смена типа аутентификации с caching_sha2_password на mysql_native_password
-- (в задании указан sys_test — используем sys_temp согласно п. 1.2)
-- -----------------------------------------------------------------------------
ALTER USER 'sys_temp'@'%' IDENTIFIED WITH mysql_native_password BY 'password';
FLUSH PRIVILEGES;

-- -----------------------------------------------------------------------------
-- 1.7. Восстановление дампа sakila (выполняется из командной строки):
--
--   mysql -h 127.0.0.1 -P 3306 -u sys_temp -ppassword sakila < sakila-db/sakila-schema.sql
--   mysql -h 127.0.0.1 -P 3306 -u sys_temp -ppassword sakila < sakila-db/sakila-data.sql
--
-- Или через docker exec:
--   docker exec -i mysql-sakila mysql -u sys_temp -ppassword sakila < sakila-db/sakila-schema.sql
--   docker exec -i mysql-sakila mysql -u sys_temp -ppassword sakila < sakila-db/sakila-data.sql
-- -----------------------------------------------------------------------------

-- -----------------------------------------------------------------------------
-- Проверка после восстановления дампа
-- -----------------------------------------------------------------------------
USE sakila;

SHOW TABLES;

SELECT COUNT(*) AS film_count FROM film;
SELECT COUNT(*) AS customer_count FROM customer;
