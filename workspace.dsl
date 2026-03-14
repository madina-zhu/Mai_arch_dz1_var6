workspace {
    name "ДЗ-01 Вариант 6 — Сервис доставки"
    description "Документирование архитектуры в Structurizr: C1, C2 и Dynamic (создание доставки)"

    !identifiers hierarchical

    properties {
        architect "Madina"
    }

    model {

        user = person "Пользователь" {
            description "Отправитель или получатель посылки"
            tags "Person"
        }

        admin = person "Администратор" {
            description "Сотрудник службы доставки, управляет статусами"
            tags "Person"
        }

        emailSystem = softwareSystem "Email Service" {
            description "Внешний SMTP-сервер для отправки email-уведомлений"
            tags "External"
        }

        smsSystem = softwareSystem "SMS Service" {
            description "Внешний HTTP-сервис для отправки SMS"
            tags "External"
        }

        geoSystem = softwareSystem "Geocoding Service" {
            description "Внешний сервис проверки и нормализации адресов"
            tags "External"
        }

        authSystem = softwareSystem "Auth Provider" {
            description "Внешний провайдер аутентификации"
            tags "External"
        }

        deliverySystem = softwareSystem "Сервис доставки" {
            description "Система управления доставками посылок"

            webApp = container "Веб-приложение" {
                description "Веб-интерфейс для пользователей и администраторов"
                technology "React 18, TypeScript"
                tags "Container", "Web"
            }

            apiGateway = container "API Gateway" {
                description "Единая точка входа, маршрутизация, аутентификация"
                technology "Java 17, Spring Boot 3.1"
                tags "Container", "Java"
            }

            userService = container "User Service" {
                description "Регистрация, аутентификация, поиск пользователей"
                technology "Java 17, Spring Boot 3.1"
                tags "Container", "Java"
            }

            parcelService = container "Parcel Service" {
                description "Создание посылок, генерация трек-номера"
                technology "Java 17, Spring Boot 3.1"
                tags "Container", "Java"
            }

            deliveryService = container "Delivery Service" {
                description "Бизнес-логика доставки"
                technology "Java 17, Spring Boot 3.1"
                tags "Container", "Java"
            }

            userDb = container "User Database" {
                description "Хранение данных пользователей"
                technology "PostgreSQL 15"
                tags "Container", "Database"
            }

            parcelDb = container "Parcel Database" {
                description "Хранение данных посылок"
                technology "PostgreSQL 15"
                tags "Container", "Database"
            }

            deliveryDb = container "Delivery Database" {
                description "Хранение данных доставок"
                technology "PostgreSQL 15"
                tags "Container", "Database"
            }

            messageBroker = container "Message Broker" {
                description "Асинхронная коммуникация между сервисами"
                technology "RabbitMQ"
                tags "Container"
            }

            webApp -> apiGateway "Отправляет HTTP-запросы" "HTTPS"
            apiGateway -> authSystem "Проверяет аутентификацию" "OAuth2"
            apiGateway -> userService "Маршрутизирует запросы" "REST"
            apiGateway -> parcelService "Маршрутизирует запросы" "REST"
            apiGateway -> deliveryService "Маршрутизирует запросы" "REST"
            userService -> userDb "Читает и записывает" "JDBC"
            parcelService -> parcelDb "Читает и записывает" "JDBC"
            deliveryService -> deliveryDb "Читает и записывает" "JDBC"
            deliveryService -> geoSystem "Проверяет адрес" "REST"
            deliveryService -> messageBroker "Публикует события" "AMQP"
            messageBroker -> emailSystem "Отправляет уведомления" "SMTP"
            messageBroker -> smsSystem "Отправляет уведомления" "HTTP"

            // Добавляем прямую связь между сервисами для dynamic диаграммы
            deliveryService -> parcelService "Запрашивает данные посылки" "REST"
        }

        user -> deliverySystem.webApp "Использует систему" "HTTPS"
        admin -> deliverySystem.webApp "Управляет системой" "HTTPS"
    }

    views {
        systemContext deliverySystem "C1-SystemContext" {
            include user
            include admin
            include deliverySystem
            include emailSystem
            include smsSystem
            include geoSystem
            include authSystem
            autolayout lr
            title "C1 – Контекст системы доставки"
        }

        container deliverySystem "C2-Containers" {
            include *
            autolayout tb
            title "C2 – Диаграмма контейнеров"
        }

        dynamic deliverySystem "D1-CreateDelivery" {
            title "D1 – Создание доставки"

            user -> deliverySystem.webApp "1. Создаёт доставку" "HTTPS"
            deliverySystem.webApp -> deliverySystem.apiGateway "2. POST /api/deliveries" "HTTPS"
            deliverySystem.apiGateway -> deliverySystem.deliveryService "3. Создание доставки" "REST"
            deliverySystem.deliveryService -> geoSystem "4. Проверка адреса" "REST"
            geoSystem -> deliverySystem.deliveryService "4.1 Адрес подтверждён" "REST"
            deliverySystem.deliveryService -> deliverySystem.parcelService "5. Проверка посылки" "REST"
            deliverySystem.parcelService -> deliverySystem.deliveryService "5.1 Посылка найдена" "REST"
            deliverySystem.deliveryService -> deliverySystem.deliveryDb "6. Сохранение" "JDBC"
            deliverySystem.deliveryDb -> deliverySystem.deliveryService "6.1 Сохранено" "JDBC"
            deliverySystem.deliveryService -> deliverySystem.messageBroker "7. Публикация события" "AMQP"
            deliverySystem.messageBroker -> emailSystem "8. Отправка email" "SMTP"
            deliverySystem.messageBroker -> smsSystem "9. Отправка SMS" "HTTP"
            deliverySystem.deliveryService -> deliverySystem.apiGateway "10. Возврат результата" "REST"
            deliverySystem.apiGateway -> deliverySystem.webApp "11. 201 Created" "HTTPS"
            deliverySystem.webApp -> user "12. Отображение статуса" "HTTPS"

            autolayout lr
        }

        styles {
            element "Person" {
                shape Person
                background #08427b
                color #ffffff
            }
            element "External" {
                shape RoundedBox
                background #6c6c6c
                color #ffffff
                border dashed
            }
            element "Container" {
                shape RoundedBox
                background #438dd5
                color #ffffff
            }
            element "Database" {
                shape Cylinder
                background #438dd5
                color #ffffff
            }
        }
    }
}