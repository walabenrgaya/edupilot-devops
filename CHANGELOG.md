# Changelog

## v1.1.0

- New smoke test: the security header `X-Content-Type-Options: nosniff` is present

## v1.0.0

- Multi-stage Dockerfile with Node 20, 22 and 24, npm cache and healthcheck
- Application version shown in `/api/health`
- 3 Jenkins pipelines: pull request, dev and release
- Parallel dev builds on Node 20, 22 and 24
- Automatic smoke tests with a Passed or Failed result
- Archived logs, smoke results and pipeline report
- `main` and `dev` protected, with review and Jenkins check required
