# HRMS Microservices

Microservices-based Human Resource Management System integrated into `hcl-9541`.

## Architecture & Ports

| Service | Folder | Spring Application Name | Port |
|---|---|---|---|
| Eureka Discovery Server | `hrmsEurekaServer/` | `hrmsEurekaServer` | `8761` |
| API Gateway | `hrmsApiGateway/` | `hrmsapigateway` | `8080` |
| Employee & Attendance Service | `hrmsdatabase/` | `attendance-service` | `8081` |
| Payroll Service | `hrmsPayroll/` | `payroll-service` | `8082` |
| React Frontend (Vite) | `hrms-frontend/` | — | `5173` |

## Prerequisites

- Java 25 (`jdk-25`)
- Node.js & npm
- MySQL running on `localhost:3306`

Databases (`hrms_hrmsdatabase` and `hrms_payroll`) are configured with `createDatabaseIfNotExist=true`. Credentials default to `root` / `Basti@1014` and can be overridden via `DB_USERNAME` and `DB_PASSWORD` environment variables.

## Startup Order

1. **Eureka Server** (`hrmsEurekaServer`):
   ```powershell
   cd hrmsEurekaServer
   .\mvnw.cmd spring-boot:run
   ```
2. **Employee & Attendance Service** (`hrmsdatabase`):
   ```powershell
   cd hrmsdatabase
   .\mvnw.cmd spring-boot:run
   ```
3. **Payroll Service** (`hrmsPayroll`):
   ```powershell
   cd hrmsPayroll
   .\mvnw.cmd spring-boot:run
   ```
4. **API Gateway** (`hrmsApiGateway`):
   ```powershell
   cd hrmsApiGateway
   .\mvnw.cmd spring-boot:run
   ```
5. **Frontend** (`hrms-frontend`):
   ```powershell
   cd hrms-frontend
   npm install
   npm run dev
   ```

The Vite dev server proxies `/v1/user/api` and `/api/payroll` to `http://localhost:8080`.
