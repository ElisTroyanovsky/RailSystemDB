# Israel Railways Management System (SQL) 🚆
![Microsoft SQL Server](https://img.shields.io/badge/Microsoft%20SQL%20Server-CC2927?style=for-the-badge&logo=microsoft-sql-server&logoColor=white)
![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?style=for-the-badge&logo=docker&logoColor=white)

A comprehensive relational database project designed to manage the operations of Israel Railways, including train scheduling, crew assignments, ticketing, and passenger tracking.

## 🛠️ Technologies Used
* **Microsoft SQL Server (MSSQL)**: Core relational engine.
* **Docker**: Used to containerize the SQL Server environment for consistent development and easy deployment.
* **T-SQL**: Advanced queries, stored procedures, and transactions.

## 📋 Project Features
* **Infrastructure & Equipment**: Management of stations, trains, and carriages (handling capacities and types).
* **Operations**: Tracking rides, departure/arrival times, and preventing overbooking.
* **Crew Management**: Advanced assignment logic for drivers and inspectors using inheritance structures.
* **Ticketing System**: Secure ticket purchasing process wrapped in a SQL Transaction to ensure data integrity.

## 🗄️ Entity Relationship Diagram (ERD)
<img width="683" height="556" alt="ERD_Diagram" src="https://github.com/user-attachments/assets/e8e5313c-6e97-4609-8fa0-2f5365efc4d3" />

## 📄 Full Documentation
For a detailed breakdown of the business logic, user permissions, and sample queries, please see the [Documentation.pdf](MSSQL_Train_Documentation.pdf) included in this repository.
