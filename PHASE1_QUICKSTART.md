# Phase 1: CI/CD Setup - Quick Start Guide

## 🎯 What Has Been Created

✅ **CI/CD Pipeline Files**
- `.github/workflows/frontend-ci.yml` - Frontend automation pipeline
- `.github/workflows/backend-ci.yml` - Backend automation pipeline

✅ **Configuration Files**
- ESLint configuration for code quality
- Prettier configuration for code formatting
- Vitest configuration for frontend testing
- Jest configuration for backend testing

✅ **Test Files**
- Frontend sample test
- Backend sample test

✅ **Documentation**
- `CI_CD_Setup.md` - Complete CI/CD documentation

---

## 🚀 Getting Started (Step by Step)

### Step 1: Install Dependencies

#### Frontend
```powershell
cd frontend
npm install
```

This will install all required dependencies including:
- Testing libraries (vitest, @testing-library/react)
- Linting tools (eslint, prettier)
- Build tools (vite)

#### Backend
```powershell
cd backend
npm install
```

This will install:
- Testing framework (jest, supertest)
- Linting tools (eslint, prettier)
- Server dependencies (express, pg, cors)

---

### Step 2: Test Locally Before Pushing

#### Frontend Tests

```powershell
# Navigate to frontend directory
cd frontend

# Run linting
npm run lint

# Check code formatting
npm run format:check

# Run tests
npm test

# Build the application
npm run build
```

#### Backend Tests

```powershell
# Navigate to backend directory
cd backend

# Run linting
npm run lint

# Check code formatting
npm run format:check

# Run tests
npm test

# Start the server (to verify it works)
npm start
```

---

### Step 3: Configure GitHub Secrets

1. **Go to your GitHub repository**
   - Navigate to: `https://github.com/YOUR_USERNAME/YOUR_REPO`

2. **Access Settings**
   - Click on "Settings" tab
   - Click on "Secrets and variables" → "Actions"

3. **Add Docker Hub Credentials**

   **DOCKER_USERNAME**
   - Click "New repository secret"
   - Name: `DOCKER_USERNAME`
   - Value: Your Docker Hub username
   - Click "Add secret"

   **DOCKER_PASSWORD**
   - Click "New repository secret"
   - Name: `DOCKER_PASSWORD`
   - Value: Your Docker Hub access token
   - Click "Add secret"

   > **How to get Docker Hub token:**
   > 1. Go to https://hub.docker.com
   > 2. Sign in to your account
   > 3. Click your username → Account Settings
   > 4. Security → New Access Token
   > 5. Copy the token (it starts with `dckr_pat_`)

4. **Add Optional Secrets** (Recommended)

   **VITE_API_URL**
   - Name: `VITE_API_URL`
   - Value: `http://your-backend-url:3000/api`
   
   **SNYK_TOKEN** (Optional - for advanced security scanning)
   - Sign up at https://snyk.io
   - Get your API token from Account Settings
   - Name: `SNYK_TOKEN`
   - Value: Your Snyk token

---

### Step 4: Initialize Git Repository (If Not Already)

```powershell
# Check if git is initialized
git status

# If not initialized:
git init
git add .
git commit -m "Initial commit with CI/CD setup"

# Add remote repository (replace with your GitHub repo URL)
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git

# Push to GitHub
git branch -M main
git push -u origin main
```

---

### Step 5: Verify Pipeline Execution

1. **Push Your Code**
   ```powershell
   git add .
   git commit -m "Add CI/CD pipelines"
   git push origin main
   ```

2. **Check GitHub Actions**
   - Go to your repository on GitHub
   - Click on "Actions" tab
   - You should see workflows running

3. **Monitor Progress**
   - Click on the running workflow
   - Watch each job execute
   - Check logs if any job fails

---

## 🔧 Troubleshooting Common Issues

### Issue: npm install fails

**Solution:**
```powershell
# Delete package-lock.json and node_modules
rm package-lock.json
rm -r node_modules

# Clear npm cache
npm cache clean --force

# Reinstall
npm install
```

---

### Issue: ESLint errors

**Solution:**
```powershell
# Auto-fix linting issues
npm run lint -- --fix

# Check what needs manual fixing
npm run lint
```

---

### Issue: Tests fail locally

**Frontend:**
```powershell
cd frontend
# Make sure vitest is installed
npm install --save-dev vitest jsdom @testing-library/react @testing-library/jest-dom

# Run tests with verbose output
npm test -- --reporter=verbose
```

**Backend:**
```powershell
cd backend
# Make sure jest is installed
npm install --save-dev jest supertest

# Run tests with verbose output
npm test -- --verbose
```

---

### Issue: Docker secrets not working

1. **Verify secrets are set correctly**
   - GitHub → Settings → Secrets → Actions
   - Check `DOCKER_USERNAME` and `DOCKER_PASSWORD` exist

2. **Verify Docker Hub token is valid**
   - Token should start with `dckr_pat_`
   - Token should not be expired
   - Token should have read/write permissions

---

### Issue: Pipeline doesn't trigger

**Check:**
1. Workflow files are in `.github/workflows/` directory
2. Files are named correctly (`.yml` extension)
3. YAML syntax is valid
4. You're pushing to `main` or `develop` branch
5. Changes are in `frontend/` or `backend/` directories

---

## 📝 What Happens Next?

### When You Push Code:

1. **Automatic Trigger**
   - GitHub detects changes in frontend/ or backend/
   - Appropriate pipeline starts automatically

2. **Pipeline Execution**
   - Code quality checks run first
   - Tests execute with database (backend)
   - Security scanning happens
   - Docker images build (only on main branch)

3. **Results**
   - Green checkmark ✅ = All passed
   - Red X ❌ = Something failed (check logs)
   - Yellow circle 🟡 = Still running

4. **Docker Images**
   - Pushed to Docker Hub (only on main branch)
   - Tagged with commit SHA and "latest"
   - Ready for deployment in Phase 3

---

## 📊 Verify Everything Works

Run this checklist:

### ✅ Frontend Checklist

```powershell
cd frontend

# 1. Dependencies installed?
npm list

# 2. Linting works?
npm run lint

# 3. Tests work?
npm test

# 4. Build works?
npm run build

# 5. All good? Push!
git add .
git commit -m "Test frontend pipeline"
git push origin main
```

### ✅ Backend Checklist

```powershell
cd backend

# 1. Dependencies installed?
npm list

# 2. Linting works?
npm run lint

# 3. Tests work?
npm test

# 4. Server starts?
npm start
# (Press Ctrl+C to stop)

# 5. All good? Push!
git add .
git commit -m "Test backend pipeline"
git push origin main
```

---

## 🎉 Success Indicators

You'll know Phase 1 is complete when:

1. ✅ All dependencies install without errors
2. ✅ Tests run successfully locally
3. ✅ Linting passes without critical errors
4. ✅ GitHub Actions workflows appear in Actions tab
5. ✅ Pipeline runs automatically on push
6. ✅ All pipeline jobs show green checkmarks
7. ✅ Docker images appear in Docker Hub (after main branch push)

---

## 📚 Next Steps - Phase 2

Once Phase 1 is complete and working:

1. **Review CI/CD Pipeline Results**
   - Check all jobs passed
   - Fix any failing tests or linting issues

2. **Ready for Phase 2: Docker Containerization**
   - Create Dockerfiles for frontend and backend
   - Create .dockerignore files
   - Create docker-compose.yml for local development
   - Test containers locally

---

## 🆘 Need Help?

### Check These Resources:

1. **CI_CD_Setup.md** - Comprehensive documentation
2. **GitHub Actions Logs** - Detailed execution logs
3. **Package.json** - Available npm scripts

### Common Commands Reference:

```powershell
# Frontend
cd frontend
npm install          # Install dependencies
npm run dev          # Start dev server
npm run build        # Build for production
npm test             # Run tests
npm run lint         # Check code quality
npm run format       # Format code

# Backend
cd backend
npm install          # Install dependencies
npm start            # Start server
npm run dev          # Start with nodemon
npm test             # Run tests
npm run lint         # Check code quality
npm run format       # Format code
```

---

## 📧 Support

If you encounter issues:
1. Check the troubleshooting section above
2. Review GitHub Actions logs
3. Check the detailed CI_CD_Setup.md documentation
4. Verify all secrets are configured correctly

---

**Phase 1 Setup Complete!** 🚀

You now have a fully automated CI/CD pipeline that will:
- ✅ Test your code on every push
- ✅ Enforce code quality standards
- ✅ Scan for security vulnerabilities
- ✅ Build Docker images automatically
- ✅ Provide fast feedback on code changes

**Ready to proceed to Phase 2!**
