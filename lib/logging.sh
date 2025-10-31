#!/bin/bash
# Logging Library
# Provides standardized logging functions for all scripts

# Color codes for terminal output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m' # No Color

# Log levels
readonly LOG_LEVEL_DEBUG=0
readonly LOG_LEVEL_INFO=1
readonly LOG_LEVEL_WARN=2
readonly LOG_LEVEL_ERROR=3
readonly LOG_LEVEL_SUCCESS=4

# Default log level (can be overridden by environment variable)
LOG_LEVEL=${LOG_LEVEL:-$LOG_LEVEL_INFO}

# Log file (optional)
LOG_FILE=${LOG_FILE:-""}

# Get timestamp
get_timestamp() {
    date '+%Y-%m-%d %H:%M:%S'
}

# Write to log file if configured
write_to_file() {
    local message="$1"
    if [[ -n "$LOG_FILE" ]]; then
        echo "$message" >> "$LOG_FILE"
    fi
}

# Log debug message
log_debug() {
    if [[ $LOG_LEVEL -le $LOG_LEVEL_DEBUG ]]; then
        local message="[$(get_timestamp)] DEBUG: $*"
        echo -e "${BLUE}${message}${NC}" >&2
        write_to_file "$message"
    fi
}

# Log info message
log_info() {
    if [[ $LOG_LEVEL -le $LOG_LEVEL_INFO ]]; then
        local message="[$(get_timestamp)] INFO: $*"
        echo -e "${message}" >&2
        write_to_file "$message"
    fi
}

# Log warning message
log_warn() {
    if [[ $LOG_LEVEL -le $LOG_LEVEL_WARN ]]; then
        local message="[$(get_timestamp)] WARN: $*"
        echo -e "${YELLOW}${message}${NC}" >&2
        write_to_file "$message"
    fi
}

# Log error message
log_error() {
    if [[ $LOG_LEVEL -le $LOG_LEVEL_ERROR ]]; then
        local message="[$(get_timestamp)] ERROR: $*"
        echo -e "${RED}${message}${NC}" >&2
        write_to_file "$message"
    fi
}

# Log success message
log_success() {
    if [[ $LOG_LEVEL -le $LOG_LEVEL_SUCCESS ]]; then
        local message="[$(get_timestamp)] SUCCESS: $*"
        echo -e "${GREEN}${message}${NC}" >&2
        write_to_file "$message"
    fi
}

# Log with custom level
log() {
    local level="$1"
    shift
    case "$level" in
        DEBUG|debug)
            log_debug "$@"
            ;;
        INFO|info)
            log_info "$@"
            ;;
        WARN|warn|WARNING|warning)
            log_warn "$@"
            ;;
        ERROR|error)
            log_error "$@"
            ;;
        SUCCESS|success)
            log_success "$@"
            ;;
        *)
            log_info "$@"
            ;;
    esac
}

# Print separator line
log_separator() {
    local char="${1:--}"
    local length="${2:-50}"
    printf '%*s\n' "$length" | tr ' ' "$char" >&2
}

# Log section header
log_section() {
    log_separator "="
    log_info "$*"
    log_separator "="
}
