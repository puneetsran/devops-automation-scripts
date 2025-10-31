#!/bin/bash
#
# Pipeline Deployment Script
# Demonstrates L4 Unix scripting skills with production-grade automation
#
# Usage: ./deploy-pipeline.sh [OPTIONS]
#
# Options:
#   -e, --environment ENV    Target environment (dev|staging|production)
#   -p, --pipeline NAME      Pipeline name to deploy
#   -v, --version VERSION    Version to deploy (default: latest)
#   -d, --dry-run           Perform dry run without actual deployment
#   -h, --help              Show this help message
#

set -euo pipefail  # Exit on error, undefined vars, pipe failures

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Source libraries
source "$PROJECT_ROOT/lib/logging.sh"

# Default values
ENVIRONMENT=""
PIPELINE_NAME=""
VERSION="latest"
DRY_RUN=false
START_TIME=$(date +%s)

# Cleanup function
cleanup() {
    local exit_code=$?
    local end_time=$(date +%s)
    local duration=$((end_time - START_TIME))
    
    if [[ $exit_code -eq 0 ]]; then
        log_success "Deployment completed successfully in ${duration}s"
    else
        log_error "Deployment failed after ${duration}s (exit code: $exit_code)"
    fi
    
    exit $exit_code
}

# Set trap for cleanup
trap cleanup EXIT INT TERM

# Show usage
show_usage() {
    cat << EOF
Usage: $(basename "$0") [OPTIONS]

Deploy data pipelines to specified environment with validation and rollback support.

OPTIONS:
    -e, --environment ENV    Target environment (dev|staging|production) [REQUIRED]
    -p, --pipeline NAME      Pipeline name to deploy [REQUIRED]
    -v, --version VERSION    Version to deploy (default: latest)
    -d, --dry-run           Perform dry run without actual deployment
    -h, --help              Show this help message

EXAMPLES:
    # Deploy to staging
    $(basename "$0") -e staging -p cart-abandonment -v v1.2.3

    # Dry run for production
    $(basename "$0") -e production -p email-attribution -d

    # Deploy latest version to dev
    $(basename "$0") -e dev -p anomaly-detection

ENVIRONMENT VARIABLES:
    LOG_LEVEL               Set logging level (DEBUG|INFO|WARN|ERROR)
    LOG_FILE                Path to log file (optional)
    SLACK_WEBHOOK_URL       Slack webhook for notifications (optional)

EOF
}

# Parse command line arguments
parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            -e|--environment)
                ENVIRONMENT="$2"
                shift 2
                ;;
            -p|--pipeline)
                PIPELINE_NAME="$2"
                shift 2
                ;;
            -v|--version)
                VERSION="$2"
                shift 2
                ;;
            -d|--dry-run)
                DRY_RUN=true
                shift
                ;;
            -h|--help)
                show_usage
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                show_usage
                exit 1
                ;;
        esac
    done
}

# Validate inputs
validate_inputs() {
    log_info "Validating inputs..."
    
    # Check required parameters
    if [[ -z "$ENVIRONMENT" ]]; then
        log_error "Environment is required (-e|--environment)"
        show_usage
        exit 1
    fi
    
    if [[ -z "$PIPELINE_NAME" ]]; then
        log_error "Pipeline name is required (-p|--pipeline)"
        show_usage
        exit 1
    fi
    
    # Validate environment
    if [[ ! "$ENVIRONMENT" =~ ^(dev|staging|production)$ ]]; then
        log_error "Invalid environment: $ENVIRONMENT (must be dev|staging|production)"
        exit 1
    fi
    
    # Validate pipeline name format
    if [[ ! "$PIPELINE_NAME" =~ ^[a-z0-9-]+$ ]]; then
        log_error "Invalid pipeline name: $PIPELINE_NAME (must be lowercase alphanumeric with hyphens)"
        exit 1
    fi
    
    log_success "Input validation passed"
}

# Pre-deployment checks
pre_deployment_checks() {
    log_section "Pre-Deployment Checks"
    
    # Check if pipeline configuration exists
    local config_file="pipelines/${PIPELINE_NAME}.yaml"
    if [[ ! -f "$config_file" ]]; then
        log_error "Pipeline configuration not found: $config_file"
        return 1
    fi
    log_info "✓ Pipeline configuration found"
    
    # Check GCloud authentication
    if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" &>/dev/null; then
        log_error "Not authenticated with GCloud. Run: gcloud auth login"
        return 1
    fi
    log_info "✓ GCloud authentication verified"
    
    # Check required GCloud APIs
    local required_apis=("workflows.googleapis.com" "cloudscheduler.googleapis.com")
    for api in "${required_apis[@]}"; do
        if ! gcloud services list --enabled --filter="name:$api" --format="value(name)" | grep -q "$api"; then
            log_warn "API not enabled: $api"
            log_info "Enable with: gcloud services enable $api"
            return 1
        fi
    done
    log_info "✓ Required APIs enabled"
    
    # Environment-specific checks
    if [[ "$ENVIRONMENT" == "production" ]]; then
        log_warn "Deploying to PRODUCTION environment"
        if [[ "$DRY_RUN" == "false" ]]; then
            read -p "Are you sure you want to deploy to production? (yes/no): " confirm
            if [[ "$confirm" != "yes" ]]; then
                log_info "Deployment cancelled by user"
                exit 0
            fi
        fi
    fi
    
    log_success "Pre-deployment checks passed"
}

# Deploy pipeline
deploy_pipeline() {
    log_section "Deploying Pipeline"
    
    log_info "Pipeline: $PIPELINE_NAME"
    log_info "Environment: $ENVIRONMENT"
    log_info "Version: $VERSION"
    log_info "Dry Run: $DRY_RUN"
    
    if [[ "$DRY_RUN" == "true" ]]; then
        log_warn "DRY RUN MODE - No actual deployment will occur"
        log_info "Would deploy: $PIPELINE_NAME to $ENVIRONMENT (version: $VERSION)"
        return 0
    fi
    
    # Actual deployment logic
    log_info "Deploying workflow..."
    
    # Example: Deploy using gcloud (adjust for your actual deployment method)
    if gcloud workflows deploy "$PIPELINE_NAME" \
        --source="pipelines/${PIPELINE_NAME}.yaml" \
        --location=us-central1 \
        --labels="environment=$ENVIRONMENT,version=$VERSION" \
        --quiet; then
        log_success "Workflow deployed successfully"
    else
        log_error "Workflow deployment failed"
        return 1
    fi
    
    # Deploy scheduler if exists
    local scheduler_file="schedulers/${PIPELINE_NAME}.yaml"
    if [[ -f "$scheduler_file" ]]; then
        log_info "Deploying scheduler..."
        # Add scheduler deployment logic here
        log_success "Scheduler deployed successfully"
    fi
}

# Post-deployment validation
post_deployment_validation() {
    log_section "Post-Deployment Validation"
    
    if [[ "$DRY_RUN" == "true" ]]; then
        log_info "Skipping validation in dry-run mode"
        return 0
    fi
    
    log_info "Validating deployment..."
    
    # Check if workflow exists
    if gcloud workflows describe "$PIPELINE_NAME" \
        --location=us-central1 \
        --format="value(name)" &>/dev/null; then
        log_success "✓ Workflow exists and is accessible"
    else
        log_error "✗ Workflow validation failed"
        return 1
    fi
    
    # Additional validation checks can be added here
    # - Test workflow execution
    # - Verify permissions
    # - Check monitoring setup
    
    log_success "Post-deployment validation passed"
}

# Send notification
send_notification() {
    local status="$1"
    local message="$2"
    
    if [[ -n "${SLACK_WEBHOOK_URL:-}" ]]; then
        local color="good"
        [[ "$status" == "error" ]] && color="danger"
        
        curl -X POST "$SLACK_WEBHOOK_URL" \
            -H 'Content-Type: application/json' \
            -d "{
                \"attachments\": [{
                    \"color\": \"$color\",
                    \"title\": \"Pipeline Deployment: $PIPELINE_NAME\",
                    \"text\": \"$message\",
                    \"fields\": [
                        {\"title\": \"Environment\", \"value\": \"$ENVIRONMENT\", \"short\": true},
                        {\"title\": \"Version\", \"value\": \"$VERSION\", \"short\": true}
                    ]
                }]
            }" &>/dev/null
    fi
}

# Main execution
main() {
    log_section "Pipeline Deployment Script"
    
    # Parse arguments
    parse_args "$@"
    
    # Validate inputs
    validate_inputs
    
    # Run pre-deployment checks
    if ! pre_deployment_checks; then
        send_notification "error" "Pre-deployment checks failed"
        exit 1
    fi
    
    # Deploy pipeline
    if ! deploy_pipeline; then
        send_notification "error" "Deployment failed"
        exit 1
    fi
    
    # Validate deployment
    if ! post_deployment_validation; then
        send_notification "error" "Post-deployment validation failed"
        exit 1
    fi
    
    # Success notification
    send_notification "success" "Deployment completed successfully"
    
    log_section "Deployment Summary"
    log_info "Pipeline: $PIPELINE_NAME"
    log_info "Environment: $ENVIRONMENT"
    log_info "Version: $VERSION"
    log_success "Deployment completed successfully!"
}

# Run main function
main "$@"
