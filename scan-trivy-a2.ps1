# Run Artefact A2 (Container Vulnerability Assessment Using Trivy) for Libra
$ErrorActionPreference = "Stop"

# Verify Docker daemon is running
docker info > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Error "Docker Desktop is not running. Please start Docker Desktop and re-run .\scan-trivy-a2.ps1"
    exit 1
}

New-Item -ItemType Directory -Force security-reports/trivy | Out-Null

Write-Host "1/8 Building Libra Docker images..."
docker build -t libra-backend:v1 ./backend
docker build -t libra-frontend:v1 ./frontend
docker pull mongo:7

Write-Host "2/8 Recording Trivy version..."
docker run --rm aquasec/trivy:latest --version | Out-File -Encoding utf8 security-reports/trivy/trivy-version.txt

Write-Host "3/8 Exporting Docker images to .tar archives..."
docker save -o security-reports/trivy/libra-backend.tar libra-backend:v1
docker save -o security-reports/trivy/libra-frontend.tar libra-frontend:v1
docker save -o security-reports/trivy/mongodb.tar mongo:7

Write-Host "4/8 Scanning backend image (TXT + JSON + secrets)..."
docker run --rm -v trivy-cache:/root/.cache/ -v "${PWD}:/workspace" aquasec/trivy:latest image --scanners vuln --format table --output /workspace/security-reports/trivy/backend-before.txt --input /workspace/security-reports/trivy/libra-backend.tar
docker run --rm -v trivy-cache:/root/.cache/ -v "${PWD}:/workspace" aquasec/trivy:latest image --scanners vuln --format json --output /workspace/security-reports/trivy/backend-before.json --input /workspace/security-reports/trivy/libra-backend.tar
docker run --rm -v trivy-cache:/root/.cache/ -v "${PWD}:/workspace" aquasec/trivy:latest image --scanners secret --format json --output /workspace/security-reports/trivy/backend-secrets-before.json --input /workspace/security-reports/trivy/libra-backend.tar

Write-Host "5/8 Scanning frontend image (TXT + JSON)..."
docker run --rm -v trivy-cache:/root/.cache/ -v "${PWD}:/workspace" aquasec/trivy:latest image --scanners vuln --format table --output /workspace/security-reports/trivy/frontend-before.txt --input /workspace/security-reports/trivy/libra-frontend.tar
docker run --rm -v trivy-cache:/root/.cache/ -v "${PWD}:/workspace" aquasec/trivy:latest image --scanners vuln --format json --output /workspace/security-reports/trivy/frontend-before.json --input /workspace/security-reports/trivy/libra-frontend.tar

Write-Host "6/8 Scanning MongoDB image (JSON)..."
docker run --rm -v trivy-cache:/root/.cache/ -v "${PWD}:/workspace" aquasec/trivy:latest image --scanners vuln --format json --output /workspace/security-reports/trivy/mongodb-before.json --input /workspace/security-reports/trivy/mongodb.tar

Write-Host "7/8 Scanning project filesystem, secrets, and misconfigurations..."
docker run --rm -v trivy-cache:/root/.cache/ -v "${PWD}:/workspace:ro" -v "${PWD}/security-reports/trivy:/output" aquasec/trivy:latest fs --scanners vuln --include-dev-deps --skip-dirs /workspace/security-reports --skip-dirs /workspace/trivy-config-lab --format json --output /output/filesystem-before.json /workspace
docker run --rm -v trivy-cache:/root/.cache/ -v "${PWD}:/workspace:ro" -v "${PWD}/security-reports/trivy:/output" aquasec/trivy:latest fs --scanners secret --skip-dirs /workspace/security-reports --skip-dirs /workspace/trivy-config-lab --format json --output /output/secrets-before.json /workspace
docker run --rm -v trivy-cache:/root/.cache/ -v "${PWD}:/workspace:ro" -v "${PWD}/security-reports/trivy:/output" aquasec/trivy:latest config --skip-dirs /workspace/security-reports --skip-dirs /workspace/trivy-config-lab --format json --output /output/misconfiguration-before.json /workspace

Write-Host "8/8 Cleaning up exported .tar archives..."
Remove-Item security-reports/trivy/*.tar

Write-Host "`nDone! Generated reports in security-reports/trivy/:"
Get-ChildItem security-reports/trivy
