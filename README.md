# 🛠️ DevOps Automation Scripts

[![Shell Scripts](https://img.shields.io/badge/Shell-Bash-green.svg)](https://www.gnu.org/software/bash/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![CI/CD](https://github.com/puneetsran/devops-automation-scripts/actions/workflows/test-scripts.yml/badge.svg)](https://github.com/puneetsran/devops-automation-scripts/actions)

A comprehensive collection of production-ready bash scripts for DevOps automation, demonstrating advanced Unix scripting skills for L4 Data Engineer role requirements.

## 🎯 Purpose

This repository showcases:
- **Advanced Unix/Bash Scripting**: Production-grade automation scripts
- **DevOps Best Practices**: Error handling, logging, validation
- **Infrastructure Automation**: Deployment, backup, monitoring
- **Data Engineering Operations**: Pipeline deployment, data validation
- **CI/CD Integration**: Automated testing and deployment

## 📁 Project Structure

```
devops-automation-scripts/
├── deployment/              # Deployment automation
│   ├── deploy-pipeline.sh   # Deploy data pipelines
│   ├── rollback.sh          # Rollback deployments
│   └── multi-env-deploy.sh  # Multi-environment deployment
├── data-ops/                # Data operations
│   ├── validate-data.sh     # Data quality validation
│   ├── backup-data.sh       # Data backup automation
│   └── restore-data.sh      # Data restoration
├── monitoring/              # Monitoring & alerting
│   ├── health-check.sh      # System health checks
│   ├── alert-manager.sh     # Alert management
│   └── log-analyzer.sh      # Log analysis
├── ci-cd/                   # CI/CD automation
│   ├── run-tests.sh         # Test execution
│   ├── build-deploy.sh      # Build and deploy
│   └── quality-gates.sh     # Quality gate checks
├── utilities/               # Utility scripts
│   ├── setup-env.sh         # Environment setup
│   ├── cleanup.sh           # Resource cleanup
│   └── config-manager.sh    # Configuration management
├── lib/                     # Shared libraries
│   ├── common.sh            # Common functions
│   ├── logging.sh           # Logging utilities
│   └── validation.sh        # Validation functions
├── tests/                   # Script tests
│   └── test-all.sh          # Test runner
├── docs/                    # Documentation
│   ├── DEPLOYMENT.md        # Deployment guide
│   ├── BEST_PRACTICES.md    # Scripting best practices
│   └── TROUBLESHOOTING.md   # Troubleshooting guide
└── examples/                # Usage examples
    └── pipeline-deployment/ # Example pipeline deployment
```

## 🚀 Quick Start

### Prerequisites
```bash
# Required
bash 4.0+
git
curl

# Optional (for specific scripts)
docker
gcloud CLI
python3
```

### Installation
```bash
# Clone the repository
git clone https://github.com/puneetsran/devops-automation-scripts.git
cd devops-automation-scripts

# Make scripts executable
chmod +x deployment/*.sh
chmod +x data-ops/*.sh
chmod +x monitoring/*.sh
chmod +x ci-cd/*.sh
chmod +x utilities/*.sh

# Run setup
./utilities/setup-env.sh
```

## 📚 Script Categories

### 1. Deployment Automation

#### Deploy Data Pipeline
```bash
./deployment/deploy-pipeline.sh \
  --environment production \
  --pipeline cart-abandonment \
  --version v1.2.3 \
  --dry-run
```

**Features:**
- Multi-environment support (dev/staging/prod)
- Dry-run mode for validation
- Automatic rollback on failure
- Deployment verification
- Slack/email notifications

#### Rollback Deployment
```bash
./deployment/rollback.sh \
  --environment production \
  --pipeline cart-abandonment \
  --version v1.2.2
```

### 2. Data Operations

#### Data Validation
```bash
./data-ops/validate-data.sh \
  --dataset customer_data \
  --table transactions \
  --checks schema,nulls,duplicates \
  --threshold 99.5
```

**Validation Checks:**
- Schema validation
- Null value detection
- Duplicate detection
- Data freshness
- Row count validation
- Custom SQL checks

#### Automated Backup
```bash
./data-ops/backup-data.sh \
  --source bigquery://project/dataset \
  --destination gs://backup-bucket/$(date +%Y%m%d) \
  --retention 30 \
  --compress
```

### 3. Monitoring & Health Checks

#### System Health Check
```bash
./monitoring/health-check.sh \
  --services "pipeline-api,database,cache" \
  --alert-threshold 90 \
  --output json
```

**Monitors:**
- Service availability
- API response times
- Database connections
- Disk usage
- Memory usage
- Pipeline execution status

#### Log Analysis
```bash
./monitoring/log-analyzer.sh \
  --log-file /var/log/pipeline.log \
  --pattern "ERROR|CRITICAL" \
  --last 24h \
  --alert
```

### 4. CI/CD Automation

#### Run Tests
```bash
./ci-cd/run-tests.sh \
  --type all \
  --coverage 80 \
  --parallel 4
```

**Test Types:**
- Unit tests
- Integration tests
- End-to-end tests
- Performance tests
- Security scans

#### Quality Gates
```bash
./ci-cd/quality-gates.sh \
  --code-coverage 80 \
  --test-pass-rate 100 \
  --security-scan pass \
  --lint-errors 0
```

## 🎓 Learning Objectives

This repository demonstrates L4 Data Engineer skills:

### ✅ Advanced Bash Scripting
- Error handling with `set -euo pipefail`
- Function libraries and code reuse
- Argument parsing and validation
- Signal handling and cleanup
- Process management

### ✅ DevOps Best Practices
- Idempotent operations
- Comprehensive logging
- Configuration management
- Secret management
- Automated testing

### ✅ Production Readiness
- Rollback capabilities
- Health checks
- Monitoring integration
- Documentation
- Error recovery

## 📖 Script Examples

### Example 1: Deployment Script with Error Handling

```bash
#!/bin/bash
set -euo pipefail  # Exit on error, undefined vars, pipe failures

# Source common functions
source "$(dirname "$0")/../lib/common.sh"
source "$(dirname "$0")/../lib/logging.sh"

# Configuration
ENVIRONMENT="${1:-staging}"
PIPELINE_NAME="${2:-}"
VERSION="${3:-latest}"

# Validate inputs
validate_environment() {
    if [[ ! "$ENVIRONMENT" =~ ^(dev|staging|production)$ ]]; then
        log_error "Invalid environment: $ENVIRONMENT"
        exit 1
    fi
}

# Deploy function
deploy_pipeline() {
    log_info "Deploying $PIPELINE_NAME to $ENVIRONMENT (version: $VERSION)"
    
    # Pre-deployment checks
    run_health_checks || {
        log_error "Health checks failed"
        return 1
    }
    
    # Deploy
    gcloud workflows deploy "$PIPELINE_NAME" \
        --source="pipelines/${PIPELINE_NAME}.yaml" \
        --location=us-central1 || {
        log_error "Deployment failed"
        trigger_rollback
        return 1
    }
    
    # Post-deployment validation
    validate_deployment || {
        log_error "Validation failed"
        trigger_rollback
        return 1
    }
    
    log_success "Deployment successful"
}

# Main execution
main() {
    validate_environment
    deploy_pipeline
}

main "$@"
```

### Example 2: Data Validation Script

```bash
#!/bin/bash
set -euo pipefail

# Validate data quality
validate_data_quality() {
    local dataset=$1
    local table=$2
    local threshold=${3:-99.0}
    
    log_info "Validating $dataset.$table (threshold: $threshold%)"
    
    # Check for nulls
    null_count=$(bq query --use_legacy_sql=false \
        "SELECT COUNT(*) FROM \`$dataset.$table\` WHERE customer_id IS NULL")
    
    # Check for duplicates
    dup_count=$(bq query --use_legacy_sql=false \
        "SELECT COUNT(*) - COUNT(DISTINCT customer_id) FROM \`$dataset.$table\`")
    
    # Calculate quality score
    total_rows=$(bq query --use_legacy_sql=false \
        "SELECT COUNT(*) FROM \`$dataset.$table\`")
    
    quality_score=$(echo "scale=2; (($total_rows - $null_count - $dup_count) / $total_rows) * 100" | bc)
    
    if (( $(echo "$quality_score < $threshold" | bc -l) )); then
        log_error "Data quality below threshold: $quality_score%"
        send_alert "Data Quality Alert" "Quality score: $quality_score%"
        return 1
    fi
    
    log_success "Data quality passed: $quality_score%"
}
```

## 🧪 Testing

All scripts include automated tests:

```bash
# Run all tests
./tests/test-all.sh

# Test specific category
./tests/test-deployment.sh

# Test with coverage
./tests/test-all.sh --coverage
```

## 📊 Metrics & Monitoring

Scripts include built-in metrics:
- Execution time
- Success/failure rates
- Resource usage
- Error patterns

Example output:
```
[2025-01-31 15:30:00] INFO: Starting deployment
[2025-01-31 15:30:05] INFO: Pre-deployment checks passed
[2025-01-31 15:30:15] INFO: Deployment successful
[2025-01-31 15:30:20] SUCCESS: Total time: 20s
```

## 🔒 Security Best Practices

- No hardcoded credentials
- Secret management with environment variables
- Input validation and sanitization
- Audit logging
- Least privilege principle

## 📝 Documentation

- [Deployment Guide](docs/DEPLOYMENT.md)
- [Best Practices](docs/BEST_PRACTICES.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Contributing Guidelines](CONTRIBUTING.md)

## 🎯 L4 Skills Demonstrated

### Unix Scripting ✅
- Advanced bash features
- Error handling
- Process management
- Signal handling

### Automation ✅
- Deployment automation
- Data operations
- Monitoring
- CI/CD integration

### Production Operations ✅
- Rollback procedures
- Health checks
- Logging and monitoring
- Incident response

## 🚀 Next Steps

After mastering these scripts:
1. Integrate with Apache Airflow
2. Add Terraform for infrastructure
3. Implement SRE practices
4. Build MLOps pipelines

## 👤 Author

**Puneet Sran**
- Portfolio: [puneetsran.github.io/portfolio-website](https://puneetsran.github.io/portfolio-website/)
- GitHub: [@puneetsran](https://github.com/puneetsran)
- LinkedIn: [puneetsran](https://www.linkedin.com/in/puneetsran/)

## 📄 License

MIT License - See [LICENSE](LICENSE) for details

---

*Building production-ready automation for data engineering excellence* 🚀
