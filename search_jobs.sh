#!/bin/bash

# JobSpy API Search Script
# Usage: ./search_jobs.sh [search_term] [location] [distance] [country] [results_wanted] [job_type] [is_remote] [salary_only]
# Example: ./search_jobs.sh "python developer" "New York" 50 USA 25 fulltime true true
# Use "true" for salary_only to only show jobs with salary info

# ===== CONFIGURATION =====
# Set defaults (override with command-line arguments)
SEARCH_TERM="${1:-software engineer}"
LOCATION="${2:-Philadelphia}"
DISTANCE="${3:-20}"
COUNTRY="${4:-USA}"
RESULTS="${5:-20}"
JOB_TYPE="${6:-fulltime}"
IS_REMOTE="${7:-true}"
SALARY_ONLY="${8:-true}"

# API Configuration
API_KEY="f7099592-194f-40fd-9f11-5d04f759a1e4"
BASE_URL="http://localhost:8000"

# ===== ERROR HANDLING =====
# Check if jq is installed
if ! command -v jq &> /dev/null; then
    echo "Error: jq is not installed. Install it with: brew install jq"
    exit 1
fi

# ===== MAKE REQUEST =====
echo "Searching for: $SEARCH_TERM in $LOCATION (distance: ${DISTANCE}mi)"
echo "---"

# Build jq filter
if [ "$SALARY_ONLY" = "true" ]; then
  JQ_FILTER='.jobs[] | select(.min_amount != null and .max_amount != null) | {
    title,
    company,
    location,
    posted_date,
    job_type,
    remote: .is_remote,
    salary: "\(.min_amount)-\(.max_amount) \(.currency)",
    url: .job_url
  }'
else
  JQ_FILTER='.jobs[] | {
    title,
    company,
    location,
    posted_date,
    job_type,
    remote: .is_remote,
    salary: "\(.min_amount)-\(.max_amount) \(.currency)",
    url: .job_url
  }'
fi

curl -s -H "x-api-key: $API_KEY" \
  -X POST "$BASE_URL/api/v1/search_jobs" \
  -H "Content-Type: application/json" \
  -d "{
    \"search_term\": \"$SEARCH_TERM\",
    \"location\": \"$LOCATION\",
    \"distance\": $DISTANCE,
    \"country_indeed\": \"$COUNTRY\",
    \"results_wanted\": $RESULTS,
    \"job_type\": \"$JOB_TYPE\",
    \"is_remote\": $IS_REMOTE,
    \"enforce_annual_salary\": true
  }" | jq "$JQ_FILTER"
