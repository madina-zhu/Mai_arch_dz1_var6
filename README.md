# Домашнее задание 01  
Документирование архитектуры в Structurizr

## Вариант 6 — Сервис доставки

---

## Предметная область

Система работает со следующими объектами:

- Пользователь
- Посылка
- Доставка

---

## API

### Пользователь
- создание пользователя
- поиск пользователя по логину
- поиск пользователя по имени и фамилии

### Посылки
- создание посылки
- получение посылок пользователя

### Доставка
- создание доставки между пользователями
- получение доставок по отправителю
- получение доставок по получателю

---

## Роли пользователей

- **Пользователь** — отправитель или получатель посылки
- **Администратор** — сотрудник службы доставки, управляет статусами

---

## Внешние системы

- Email Service — отправка email-уведомлений
- SMS Service — отправка SMS-уведомлений
- Geocoding Service — проверка и нормализация адресов
- Auth Provider — аутентификация пользователей

---

## Архитектура системы

Архитектура описана с использованием **C4 Model**.

### System Context (C1)

Система взаимодействует с пользователем, администратором и внешними сервисами (Email, SMS, Geocoding, Auth).

### Container Diagram (C2)

Система состоит из 9 контейнеров:

- Веб-приложение (React 18, TypeScript)
- API Gateway (Java 17, Spring Boot 3.1)
- User Service (Java 17, Spring Boot 3.1)
- Parcel Service (Java 17, Spring Boot 3.1)
- Delivery Service (Java 17, Spring Boot 3.1)
- User Database (PostgreSQL 15)
- Parcel Database (PostgreSQL 15)
- Delivery Database (PostgreSQL 15)
- Message Broker (RabbitMQ)

Каждый сервис использует отдельную базу данных.

### Dynamic Diagram (D1)

Сценарий создания доставки:

1. Пользователь создаёт доставку через веб-приложение
2. Веб-приложение отправляет POST /api/deliveries в API Gateway
3. API Gateway передаёт запрос в Delivery Service
4. Delivery Service проверяет адрес через Geocoding Service
5. Geocoding Service возвращает подтверждённый адрес
6. Delivery Service запрашивает данные посылки у Parcel Service
7. Parcel Service проверяет наличие посылки в своей БД
8. Delivery Service сохраняет доставку в Delivery Database
9. Delivery Service публикует событие в Message Broker
10. Message Broker отправляет email через Email Service
11. Message Broker отправляет SMS через SMS Service
12. Клиенту возвращается подтверждение

---

## Технологии

- React 18, TypeScript
- Java 17, Spring Boot 3.1
- PostgreSQL 15
- RabbitMQ
- HTTPS, REST, JDBC, AMQP, SMTP, OAuth2
- Structurizr DSL

---

## Просмотр диаграмм

1. Открыть файл `workspace.dsl` в Visual Studio Code
2. Установить плагин **C4 Architecture As A Code**
3. Нажать `Ctrl+Shift+P` → **C4: Open Preview**

Диаграммы:
- C1-SystemContext
- C2-Containers
- D1-CreateDelivery