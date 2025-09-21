# 🐳 Docker Deployment

## 🚀 Quick Start with Docker

To run PsiChat with Docker, simply execute:

```bash
# Copy the example environment file
cp backend/.env.prod.example backend/.env

# Edit the environment file to set your Gemini API key
nano backend/.env

# Start all services
docker-compose up -d
```

Access the application:
- **Frontend**: http://localhost:8080
- **Backend API**: http://localhost:8000
- **API Documentation**: http://localhost:8000/docs

> **For development mode**: Frontend is accessible at http://localhost:5173
> **For Google Compute Engine**: Replace `localhost` with your instance's public IP

## 🔐 Authentication Setup

Authentication works out of the box with Docker. The system includes:

1. **Pre-created test users**:
   - Student: `estudiante@test.com` / `password123`
   - Tutor: `tutor@test.com` / `password123`
   - Admin: `admin@test.com` / `password123`

2. **JWT-based authentication** with access and refresh tokens

3. **Automatic token refresh** handled by the frontend

## ⚙️ Environment Configuration

### Backend Environment Variables

Create `backend/.env` with these settings:

```bash
# Application
ENVIRONMENT=production
DEBUG=false

# Security
SECRET_KEY=your_production_secret_key_here_change_it_and_make_it_long_and_random
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
REFRESH_TOKEN_EXPIRE_DAYS=7

# Database
DATABASE_URL=postgresql://psichat_user:psichat_password@database:5432/psichat

# Redis
REDIS_URL=redis://redis:6379

# CORS
ALLOWED_ORIGINS=[\"http://localhost\", \"http://localhost:80\", \"http://localhost:5173\", \"http://localhost:3000\"]

# Gemini AI
GEMINI_API_KEY=your_actual_gemini_api_key_here
```

### Frontend Environment Variables

Create `frontend/.env` with these settings:

```bash
VITE_API_URL=http://localhost/api
VITE_APP_NAME=PsiChat
VITE_DEBUG=false
```

## 🏗️ Development vs Production

### Development Mode

```bash
# Uses development Dockerfile and exposes ports for debugging
docker-compose -f docker-compose.dev.yml up -d
```

### Production Mode

```bash
# Uses production Dockerfiles and optimized builds
docker-compose up -d
```

## 🐞 Troubleshooting on Debian 12 and Google Compute Engine

If you're running PsiChat on Debian 12 or Google Compute Engine and encounter "container is unhealthy" errors:

1. **Start services in detached mode**:
   ```bash
   docker-compose down
   docker-compose up -d
   ```

2. **Check container status**:
   ```bash
   docker-compose ps
   ```

3. **For resource-constrained environments**, increase healthcheck timeouts in docker-compose files:
   ```yaml
   healthcheck:
     test: ["CMD-SHELL", "pg_isready -U psichat_user -d psichat"]
     interval: 30s
     timeout: 10s
     retries: 10
   ```

4. **On Google Compute Engine**, ensure firewall rules allow traffic on ports 8080, 8443, 8000, 5432, and 6379.

## 🔧 Troubleshooting Authentication

If you encounter authentication issues:

1. **Check environment variables**:
   ```bash
   docker-compose exec backend env
   ```

2. **Verify CORS settings**:
   ```bash
   # Check that ALLOWED_ORIGINS includes your frontend URL
   ```

3. **Check token validation**:
   ```bash
   # Look for JWT-related errors in backend logs
   docker-compose logs backend
   ```

4. **Test endpoints directly**:
   ```bash
   # Test login endpoint
   curl -X POST http://localhost:8000/auth/login \\
     -H \"Content-Type: application/json\" \\
     -d '{\"email\":\"estudiante@test.com\",\"password\":\"password123\"}'
   ```

## 🛡️ Security Considerations

1. **Always change the SECRET_KEY** in production
2. **Use HTTPS in production** by configuring SSL certificates
3. **Restrict ALLOWED_ORIGINS** to your actual domain
4. **Use strong passwords** for database and Redis
5. **Regularly update dependencies** with `docker-compose build --no-cache`