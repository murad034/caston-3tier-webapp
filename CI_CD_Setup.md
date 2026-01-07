# CI/CD Pipeline Setup Documentation

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [CI/CD Tool: GitHub Actions](#cicd-tool-github-actions)
- [Pipeline Stages](#pipeline-stages)
- [Frontend Pipeline](#frontend-pipeline)
- [Backend Pipeline](#backend-pipeline)
- [Setup Instructions](#setup-instructions)
- [Triggering Pipelines](#triggering-pipelines)
- [Monitoring Pipelines](#monitoring-pipelines)
- [Secrets Configuration](#secrets-configuration)
- [Best Practices](#best-practices)
- [Troubleshooting](#troubleshooting)

---

## 🎯 Overview

This document provides comprehensive information about the CI/CD pipeline setup for the BMI & Health Tracker application. The pipeline automates the build, test, security scanning, and deployment processes for both frontend and backend services.

### Key Benefits

- **Automated Testing**: Runs unit and integration tests on every commit
- **Code Quality**: Enforces linting and formatting standards
- **Security**: Performs vulnerability scanning and dependency checks
- **Docker Integration**: Automatically builds and pushes Docker images
- **Fast Feedback**: Provides immediate feedback on code changes
- **Consistent Deployments**: Ensures reproducible builds across environments

---

## 🏗️ Architecture

```mermaid
graph TB
    A[Developer Push Code] --> B{GitHub Repository}
    B --> C[Frontend Pipeline]
    B --> D[Backend Pipeline]
    
    C --> C1[Code Quality]
    C1 --> C2[Build & Test]
    C2 --> C3[Security Scan]
    C3 --> C4[Docker Build & Push]
    C4 --> C5[Notification]
    
    D --> D1[Code Quality]
    D1 --> D2[Build & Test]
    D2 --> D3[Security Scan]
    D3 --> D4[Code Coverage]
    D4 --> D5[Docker Build & Push]
    D5 --> D6[Notification]
    
    C4 --> E[Docker Hub Registry]
    D5 --> E
    
    E --> F[Ready for Deployment]
```

---

## 🔧 CI/CD Tool: GitHub Actions

### Why GitHub Actions?

We chose **GitHub Actions** as our CI/CD platform for the following reasons:

1. **Native Integration**: Seamlessly integrated with GitHub repositories
2. **No Additional Setup**: No need to configure external CI/CD servers
3. **Free for Public Repos**: Generous free tier for open-source projects
4. **Rich Ecosystem**: Large marketplace of pre-built actions
5. **YAML Configuration**: Simple, readable pipeline definitions
6. **Matrix Builds**: Easy to test across multiple environments
7. **Built-in Secrets Management**: Secure storage for credentials

### GitHub Actions Concepts

- **Workflow**: Automated process defined in YAML files
- **Job**: Set of steps executed on the same runner
- **Step**: Individual task within a job
- **Action**: Reusable unit of code
- **Runner**: Server that executes workflows
- **Trigger**: Event that starts a workflow

---

## 📊 Pipeline Stages

### Stage 1: Code Quality Checks

**Purpose**: Ensure code meets quality standards before building

**Activities**:
- ESLint for JavaScript/React code analysis
- Code formatting checks (Prettier)
- Syntax validation
- Style guide compliance

**Outcome**: Clean, consistent, maintainable code

---

### Stage 2: Build and Test

**Purpose**: Verify application builds successfully and passes all tests

**Frontend Activities**:
- Install Node.js dependencies
- Run unit tests
- Build production-ready assets
- Verify build artifacts

**Backend Activities**:
- Install Node.js dependencies
- Spin up PostgreSQL test database
- Run database migrations
- Execute unit tests
- Run integration tests
- Verify API endpoints

**Outcome**: Working application with verified functionality

---

### Stage 3: Security Scanning

**Purpose**: Identify vulnerabilities in dependencies and code

**Activities**:
- npm audit for known vulnerabilities
- Snyk security scanning
- OWASP dependency checks (backend)
- License compliance checks

**Outcome**: Secure application with no critical vulnerabilities

---

### Stage 4: Docker Build and Push

**Purpose**: Create containerized application images

**Activities**:
- Build Docker images using Dockerfile
- Tag images with version information
- Push images to Docker Hub
- Implement layer caching for faster builds
- Generate image metadata

**Outcome**: Production-ready Docker images in registry

---

### Stage 5: Code Coverage (Backend Only)

**Purpose**: Measure test coverage

**Activities**:
- Run tests with coverage reporting
- Generate coverage reports
- Upload to Codecov
- Verify coverage thresholds

**Outcome**: Visibility into test coverage metrics

---

### Stage 6: Notification

**Purpose**: Report pipeline status

**Activities**:
- Aggregate all job results
- Display overall pipeline status
- Provide actionable feedback

**Outcome**: Clear understanding of pipeline execution

---

## 🎨 Frontend Pipeline

### File: `.github/workflows/frontend-ci.yml`

### Trigger Events

The frontend pipeline runs on:

1. **Push to main/develop branches** affecting:
   - Any file in `frontend/` directory
   - The workflow file itself

2. **Pull requests to main/develop** affecting:
   - Any file in `frontend/` directory

3. **Manual trigger** via workflow_dispatch

### Jobs Overview

#### Job 1: Lint (Code Quality Checks)
- **Runner**: ubuntu-latest
- **Duration**: ~1-2 minutes
- **Dependencies**: None (runs first)

**Steps**:
```yaml
1. Checkout code
2. Setup Node.js 18.x
3. Install dependencies (npm ci)
4. Run ESLint
5. Check code formatting
```

---

#### Job 2: Build and Test
- **Runner**: ubuntu-latest
- **Duration**: ~3-5 minutes
- **Dependencies**: Requires `lint` to pass

**Steps**:
```yaml
1. Checkout code
2. Setup Node.js 18.x
3. Install dependencies
4. Run unit tests
5. Build Vite application
6. Upload build artifacts
```

**Environment Variables**:
- `VITE_API_URL`: API endpoint URL

---

#### Job 3: Docker Build and Push
- **Runner**: ubuntu-latest
- **Duration**: ~5-8 minutes
- **Dependencies**: Requires `build-and-test` to pass
- **Condition**: Only on push to main branch

**Steps**:
```yaml
1. Checkout code
2. Setup Docker Buildx
3. Login to Docker Hub
4. Extract image metadata
5. Build and push Docker image with caching
6. Display image digest
```

**Image Tags**:
- `latest` (for main branch)
- `{branch-name}-{sha}` (for commit reference)
- Semantic version tags (if using releases)

---

#### Job 4: Security Scan
- **Runner**: ubuntu-latest
- **Duration**: ~2-4 minutes
- **Dependencies**: Requires `lint` to pass

**Steps**:
```yaml
1. Checkout code
2. Setup Node.js 18.x
3. Install dependencies
4. Run npm audit
5. Run Snyk security scan
```

---

#### Job 5: Notification
- **Runner**: ubuntu-latest
- **Duration**: < 1 minute
- **Dependencies**: All previous jobs
- **Condition**: Always runs

**Steps**:
```yaml
1. Display all job statuses
2. Provide pipeline summary
```

---

## ⚙️ Backend Pipeline

### File: `.github/workflows/backend-ci.yml`

### Trigger Events

The backend pipeline runs on:

1. **Push to main/develop branches** affecting:
   - Any file in `backend/` directory
   - The workflow file itself

2. **Pull requests to main/develop** affecting:
   - Any file in `backend/` directory

3. **Manual trigger** via workflow_dispatch

### Jobs Overview

#### Job 1: Lint (Code Quality Checks)
- **Runner**: ubuntu-latest
- **Duration**: ~1-2 minutes
- **Dependencies**: None (runs first)

**Steps**:
```yaml
1. Checkout code
2. Setup Node.js 18.x
3. Install dependencies (npm ci)
4. Run ESLint
5. Check code formatting
```

---

#### Job 2: Build and Test
- **Runner**: ubuntu-latest
- **Duration**: ~5-8 minutes
- **Dependencies**: Requires `lint` to pass
- **Services**: PostgreSQL 15 database

**PostgreSQL Service Configuration**:
```yaml
Image: postgres:15-alpine
Environment:
  POSTGRES_USER: testuser
  POSTGRES_PASSWORD: testpass
  POSTGRES_DB: testdb
Port: 5432
Health Check: pg_isready every 10s
```

**Steps**:
```yaml
1. Checkout code
2. Setup Node.js 18.x
3. Install dependencies
4. Run database migrations
5. Run unit tests
6. Run integration tests
7. Verify API endpoints
```

**Environment Variables**:
- `DATABASE_URL`: PostgreSQL connection string
- `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`
- `NODE_ENV`: test

---

#### Job 3: Docker Build and Push
- **Runner**: ubuntu-latest
- **Duration**: ~5-8 minutes
- **Dependencies**: Requires `build-and-test` to pass
- **Condition**: Only on push to main branch

**Steps**:
```yaml
1. Checkout code
2. Setup Docker Buildx
3. Login to Docker Hub
4. Extract image metadata
5. Build and push Docker image with caching
6. Display image digest
```

**Image Tags**:
- `latest` (for main branch)
- `{branch-name}-{sha}` (for commit reference)
- Semantic version tags (if using releases)

---

#### Job 4: Security Scan
- **Runner**: ubuntu-latest
- **Duration**: ~3-5 minutes
- **Dependencies**: Requires `lint` to pass

**Steps**:
```yaml
1. Checkout code
2. Setup Node.js 18.x
3. Install dependencies
4. Run npm audit
5. Run Snyk security scan
6. Run OWASP dependency check
```

---

#### Job 5: Code Coverage
- **Runner**: ubuntu-latest
- **Duration**: ~4-6 minutes
- **Dependencies**: Requires `build-and-test` to pass
- **Services**: PostgreSQL 15 database

**Steps**:
```yaml
1. Checkout code
2. Setup Node.js 18.x
3. Install dependencies
4. Run tests with coverage
5. Upload coverage to Codecov
```

---

#### Job 6: Notification
- **Runner**: ubuntu-latest
- **Duration**: < 1 minute
- **Dependencies**: All previous jobs
- **Condition**: Always runs

**Steps**:
```yaml
1. Display all job statuses
2. Provide pipeline summary
```

---

## 🚀 Setup Instructions

### Prerequisites

1. **GitHub Repository**: Your code must be in a GitHub repository
2. **Docker Hub Account**: For storing Docker images
3. **Snyk Account** (Optional): For advanced security scanning
4. **Codecov Account** (Optional): For coverage reporting

### Step 1: Configure GitHub Secrets

Navigate to your repository: **Settings → Secrets and variables → Actions**

Add the following secrets:

#### Required Secrets

| Secret Name | Description | Example |
|-------------|-------------|---------|
| `DOCKER_USERNAME` | Docker Hub username | `yourusername` |
| `DOCKER_PASSWORD` | Docker Hub password or access token | `dckr_pat_xxxxx` |

#### Optional Secrets

| Secret Name | Description | Example |
|-------------|-------------|---------|
| `VITE_API_URL` | Frontend API endpoint | `https://api.example.com/api` |
| `SNYK_TOKEN` | Snyk authentication token | `xxxxx-xxxxx-xxxxx` |

### Step 2: Update Package.json Files

Add required scripts to both `frontend/package.json` and `backend/package.json`:

#### Frontend Scripts

```json
{
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview",
    "test": "vitest run",
    "test:watch": "vitest",
    "test:coverage": "vitest run --coverage",
    "lint": "eslint . --ext .js,.jsx --report-unused-disable-directives --max-warnings 0",
    "format:check": "prettier --check \"src/**/*.{js,jsx,json,css,md}\"",
    "format": "prettier --write \"src/**/*.{js,jsx,json,css,md}\""
  }
}
```

#### Backend Scripts

```json
{
  "scripts": {
    "start": "node src/server.js",
    "dev": "nodemon src/server.js",
    "test": "jest --coverage",
    "test:watch": "jest --watch",
    "test:integration": "jest --testPathPattern=integration",
    "test:coverage": "jest --coverage --coverageReporters=lcov",
    "lint": "eslint . --ext .js --report-unused-disable-directives --max-warnings 0",
    "format:check": "prettier --check \"src/**/*.{js,json}\"",
    "format": "prettier --write \"src/**/*.{js,json}\""
  }
}
```

### Step 3: Install Required Dependencies

#### Frontend

```bash
cd frontend
npm install --save-dev eslint prettier vitest @vitejs/plugin-react
npm install --save-dev @testing-library/react @testing-library/jest-dom
```

#### Backend

```bash
cd backend
npm install --save-dev eslint prettier jest supertest
```

### Step 4: Create Dockerfile (Prerequisites for Phase 2)

These will be created in Phase 2, but the pipeline expects them:

- `frontend/Dockerfile`
- `backend/Dockerfile`

### Step 5: Commit and Push

```bash
git add .github/workflows/
git commit -m "Add CI/CD pipelines for frontend and backend"
git push origin main
```

---

## 🎯 Triggering Pipelines

### Automatic Triggers

#### 1. Push to Main/Develop

```bash
git checkout main
git add .
git commit -m "Your changes"
git push origin main
```

**Result**: Both pipelines run if respective directories are affected

---

#### 2. Pull Request

```bash
git checkout -b feature/new-feature
# Make changes
git add .
git commit -m "Add new feature"
git push origin feature/new-feature
# Create PR on GitHub
```

**Result**: Pipelines run for validation (Docker push skipped)

---

#### 3. Path Filtering

The pipelines only run when relevant files change:

- Frontend pipeline: Changes in `frontend/` directory
- Backend pipeline: Changes in `backend/` directory

**Example**:
- Changing only `README.md` → No pipelines run
- Changing `frontend/src/App.jsx` → Frontend pipeline runs
- Changing `backend/src/server.js` → Backend pipeline runs

---

### Manual Triggers

Navigate to: **Actions → Select Workflow → Run workflow**

1. Choose workflow (Frontend CI/CD or Backend CI/CD)
2. Select branch
3. Click "Run workflow"

**Use cases**:
- Re-run after fixing external issues
- Test pipeline changes
- Rebuild Docker images

---

## 📊 Monitoring Pipelines

### GitHub Actions UI

1. **Navigate to Actions Tab**
   - URL: `https://github.com/your-username/your-repo/actions`

2. **View All Workflows**
   - See list of recent pipeline runs
   - Filter by workflow, branch, or status

3. **Pipeline Run Details**
   - Click on any run to see:
     - Overall status
     - Individual job status
     - Step-by-step execution logs
     - Time taken for each step

4. **Job Logs**
   - Expand any job to view detailed logs
   - Search within logs
   - Download logs for offline analysis

---

### Status Badges

Add status badges to your README.md:

```markdown
## CI/CD Status

[![Frontend CI](https://github.com/your-username/your-repo/actions/workflows/frontend-ci.yml/badge.svg)](https://github.com/your-username/your-repo/actions/workflows/frontend-ci.yml)

[![Backend CI](https://github.com/your-username/your-repo/actions/workflows/backend-ci.yml/badge.svg)](https://github.com/your-username/your-repo/actions/workflows/backend-ci.yml)
```

---

### Email Notifications

GitHub automatically sends email notifications for:
- Failed workflow runs
- Successful fixes after failures
- Workflow runs on your commits

**Configure**: Settings → Notifications → Actions

---

### Monitoring Key Metrics

Track these metrics for pipeline health:

1. **Success Rate**: Percentage of successful runs
2. **Duration**: Time taken for each job
3. **Failure Points**: Which steps fail most often
4. **Coverage Trends**: Test coverage over time
5. **Security Issues**: Number of vulnerabilities found

---

## 🔐 Secrets Configuration

### Required Secrets

#### DOCKER_USERNAME

**Purpose**: Authenticate with Docker Hub

**How to get**:
1. Sign up at https://hub.docker.com
2. Use your Docker Hub username

**Add to GitHub**:
```
Settings → Secrets → New repository secret
Name: DOCKER_USERNAME
Value: your-docker-username
```

---

#### DOCKER_PASSWORD

**Purpose**: Docker Hub authentication token

**How to get**:
1. Login to Docker Hub
2. Account Settings → Security → New Access Token
3. Copy the generated token

**Add to GitHub**:
```
Settings → Secrets → New repository secret
Name: DOCKER_PASSWORD
Value: dckr_pat_xxxxxxxxxxxxx
```

**Security Note**: Use access tokens instead of your account password

---

### Optional Secrets

#### VITE_API_URL

**Purpose**: Configure frontend API endpoint

**Example values**:
- Development: `http://localhost:3000/api`
- Staging: `https://staging-api.example.com/api`
- Production: `https://api.example.com/api`

---

#### SNYK_TOKEN

**Purpose**: Advanced security scanning

**How to get**:
1. Sign up at https://snyk.io
2. Account Settings → API Token
3. Copy the token

**Benefits**:
- Detailed vulnerability reports
- Fix recommendations
- License compliance checks

---

## ✅ Best Practices

### 1. Branch Protection

Enable branch protection rules:

```
Settings → Branches → Add rule

Branch name pattern: main
☑ Require status checks to pass before merging
☑ Require branches to be up to date before merging
  ☑ frontend-ci / build-and-test
  ☑ backend-ci / build-and-test
☑ Require pull request reviews before merging
```

---

### 2. Commit Messages

Use conventional commits:

```
feat: add user authentication
fix: resolve database connection issue
docs: update API documentation
test: add integration tests for API
ci: update Docker build process
```

---

### 3. Pull Request Workflow

1. Create feature branch
2. Make changes
3. Run tests locally
4. Push and create PR
5. Wait for CI/CD checks
6. Address any failures
7. Request review
8. Merge after approval

---

### 4. Version Tagging

Use semantic versioning for releases:

```bash
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0
```

This triggers Docker image tagging with version numbers.

---

### 5. Cache Optimization

The pipelines use caching for:
- npm dependencies
- Docker layers
- Build artifacts

**Benefits**:
- Faster pipeline execution
- Reduced resource usage
- Lower costs

---

### 6. Fail Fast

Configure jobs to fail fast when critical issues occur:
- Linting failures stop further builds
- Security critical vulnerabilities fail pipeline
- Test failures prevent deployment

---

### 7. Regular Maintenance

- Update dependencies monthly
- Review security scan results weekly
- Monitor pipeline performance
- Clean up old Docker images
- Update pipeline configurations as needed

---

## 🔧 Troubleshooting

### Common Issues and Solutions

#### Issue 1: Pipeline Fails on Lint Job

**Symptoms**:
```
Error: Failed to run ESLint
ESLint is not installed
```

**Solution**:
```bash
cd frontend  # or backend
npm install --save-dev eslint
npm run lint  # Test locally first
git add package.json package-lock.json
git commit -m "Add ESLint dependency"
git push
```

---

#### Issue 2: Docker Login Failed

**Symptoms**:
```
Error: Cannot perform an interactive login from a non TTY device
```

**Solution**:
1. Verify `DOCKER_USERNAME` and `DOCKER_PASSWORD` secrets
2. Ensure using Docker Hub access token (not password)
3. Check token hasn't expired

---

#### Issue 3: Tests Fail in CI but Pass Locally

**Symptoms**:
```
Tests pass on local machine but fail in GitHub Actions
```

**Possible Causes**:
1. **Environment differences**: Missing environment variables
2. **Database state**: Test database not properly seeded
3. **Timing issues**: Race conditions in async tests

**Solutions**:
```javascript
// Add timeouts to async tests
test('API call', async () => {
  jest.setTimeout(10000);
  // test code
});

// Use proper cleanup
afterEach(async () => {
  await cleanupDatabase();
});
```

---

#### Issue 4: Build Runs Out of Memory

**Symptoms**:
```
FATAL ERROR: Reached heap limit Allocation failed
```

**Solution**:
Add to workflow file:
```yaml
- name: Build application
  run: npm run build
  env:
    NODE_OPTIONS: "--max_old_space_size=4096"
```

---

#### Issue 5: Database Connection Failed

**Symptoms**:
```
Error: connect ECONNREFUSED 127.0.0.1:5432
```

**Solution**:
Ensure service health check is configured:
```yaml
services:
  postgres:
    options: >-
      --health-cmd pg_isready
      --health-interval 10s
      --health-timeout 5s
      --health-retries 5
```

Wait for service:
```yaml
- name: Wait for PostgreSQL
  run: |
    until pg_isready -h localhost -p 5432; do
      sleep 1
    done
```

---

#### Issue 6: Cache Not Working

**Symptoms**:
```
Pipeline takes same time every run despite caching
```

**Solution**:
1. Check cache key is consistent
2. Verify package-lock.json is committed
3. Clear GitHub Actions cache:
   ```
   Settings → Actions → Caches → Delete cache
   ```

---

#### Issue 7: Workflow Not Triggering

**Symptoms**:
```
Push code but workflow doesn't run
```

**Solutions**:
1. Check path filters match changed files
2. Verify workflow file is in `.github/workflows/`
3. Check YAML syntax (use validator)
4. Ensure branch name matches trigger pattern

---

### Getting Help

1. **Check Logs**: Always start by examining detailed logs
2. **GitHub Actions Docs**: https://docs.github.com/actions
3. **Community Forums**: GitHub Community Discussions
4. **Stack Overflow**: Tag questions with `github-actions`

---

## 📈 Pipeline Performance

### Expected Execution Times

| Pipeline | Job | Duration |
|----------|-----|----------|
| Frontend | Lint | 1-2 min |
| Frontend | Build & Test | 3-5 min |
| Frontend | Security | 2-4 min |
| Frontend | Docker | 5-8 min |
| Frontend | **Total** | **11-19 min** |
| Backend | Lint | 1-2 min |
| Backend | Build & Test | 5-8 min |
| Backend | Security | 3-5 min |
| Backend | Coverage | 4-6 min |
| Backend | Docker | 5-8 min |
| Backend | **Total** | **18-29 min** |

### Optimization Tips

1. **Use npm ci instead of npm install**: Faster, more reliable
2. **Enable caching**: Reduces dependency installation time
3. **Run jobs in parallel**: Independent jobs run simultaneously
4. **Use Docker layer caching**: Speeds up image builds
5. **Minimize dependencies**: Smaller bundle = faster builds

---

## 🎓 Next Steps

After completing Phase 1:

1. ✅ **Verify pipeline execution**: Make a commit and check pipelines run
2. ✅ **Fix any failing jobs**: Address linting, testing, or build issues
3. ✅ **Set up branch protection**: Prevent merging broken code
4. ➡️ **Phase 2**: Create Dockerfiles for containerization
5. ➡️ **Phase 3**: Design Kubernetes architecture
6. ➡️ **Phase 4**: Implement secret management
7. ➡️ **Phase 5**: Set up monitoring with Prometheus/Grafana

---

## 📝 Summary

You now have:

- ✅ Automated CI/CD pipelines for frontend and backend
- ✅ Code quality checks with linting
- ✅ Automated testing on every commit
- ✅ Security vulnerability scanning
- ✅ Docker image builds and registry push
- ✅ Code coverage reporting (backend)
- ✅ Comprehensive documentation

**Your CI/CD pipeline is ready!** 🚀

---

## 📚 Additional Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Docker Hub](https://hub.docker.com)
- [Snyk Security](https://snyk.io)
- [Codecov](https://codecov.io)
- [ESLint](https://eslint.org)
- [Prettier](https://prettier.io)
- [Vitest](https://vitest.dev)
- [Jest](https://jestjs.io)

---

**Document Version**: 1.0.0  
**Last Updated**: January 6, 2026  
**Author**: DevOps Team
