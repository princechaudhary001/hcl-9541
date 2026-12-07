# HRMS Microservices

Microservices-based Human Resource Management System integrated into `hcl-9541`.

## Architecture & Ports

| Service | Folder | Spring Application Name | Port |
|---|---|---|---|
| Eureka Discovery Server | `hrmsEurekaServer/` | `hrmsEurekaServer` | `8761` |
| API Gateway | `hrmsApiGateway/` | `hrmsapigateway` | `8080` |
| Employee & Attendance Service | `hrmsdatabase/` | `attendance-service` | `8081` |
| Payroll Service | `hrmsPayroll/` | `payroll-service` | `8082` |
| React Frontend (Vite / Nginx) | `hrms-frontend/` | — | `5173` (local) / `80` (Docker) |

## Local Development

### Prerequisites

- Java 25 (`jdk-25`)
- Node.js & npm
- MySQL running on `localhost:3306`

Databases (`hrms_hrmsdatabase` and `hrms_payroll`) are configured with `createDatabaseIfNotExist=true`. Credentials default to `root` / `1234` and can be overridden via `DB_USERNAME` and `DB_PASSWORD` environment variables. An optional `h2` Spring profile (`--spring.profiles.active=h2`) is also available for `hrmsdatabase` and `hrmsPayroll` when MySQL is not running.

### Startup Order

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

---

## Deploying to Amazon AWS EC2 (Docker Compose)

### 1. Launch an EC2 Instance

- **AMI**: Ubuntu 24.04 LTS or Amazon Linux 2023
- **Instance Type**: `t3.small` (2 GB RAM) or `t2.medium` recommended (or `t3.micro` with 2 GB swap, which [`deploy/ec2-setup.sh`](deploy/ec2-setup.sh) creates automatically)
- **Storage**: 20 GB gp3 EBS volume
- **Security Group Inbound Rules**:
  - `TCP 22` (SSH) from your IP
  - `TCP 80` (HTTP) from `0.0.0.0/0` — serves the React app and proxies `/v1/user/api/` and `/api/payroll/` through Nginx
  - *(Optional)* `TCP 8761` from your IP to inspect the Eureka dashboard
  - *(Optional)* `TCP 8080` from your IP for direct API Gateway testing

### 2. Connect & Run Setup on EC2

```bash
ssh -i your-key.pem ubuntu@<EC2-PUBLIC-IP>   # use ec2-user@ on Amazon Linux 2023

curl -fsSL https://raw.githubusercontent.com/princechaudhary001/hcl-9541/main/hrms-microservices/deploy/ec2-setup.sh -o ec2-setup.sh
chmod +x ec2-setup.sh
./ec2-setup.sh
```

Or manually after cloning the repository:

```bash
git clone https://github.com/princechaudhary001/hcl-9541.git
cd hcl-9541/hrms-microservices
cp .env.example .env
# Edit .env and set a strong MYSQL_ROOT_PASSWORD
docker compose up -d --build
```

### 3. Verify Deployment

- Open `http://<EC2-PUBLIC-IP>/` in your browser for the HRMS Portal.
- Check container status and logs on EC2:
  ```bash
  docker compose ps
  docker compose logs -f api-gateway attendance-service payroll-service
  ```
