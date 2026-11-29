#!/usr/bin/env bash
set -uo pipefail
mkdir -p reports
{
  echo "PIPELINE REPORT"
  echo "Job: ${JOB_NAME:-local}   Build: ${BUILD_NUMBER:-0}"
  echo "Branch: ${BRANCH_NAME:-}   Tag: ${TAG_NAME:-}   PR: ${CHANGE_ID:-}"
  echo "Commit: $(git rev-parse --short HEAD)   Date: $(date)"
  echo "Result: ${1:-UNKNOWN}"
  echo "--- Images";      cat reports/image-node*.txt 2>/dev/null
  echo "--- Smoke tests"; grep -E "^(Total|SMOKE RESULT)" reports/smoke-*.txt 2>/dev/null
  echo "--- Files";       ls -l reports
} > reports/pipeline-report.txt
cat reports/pipeline-report.txt
exit 0
