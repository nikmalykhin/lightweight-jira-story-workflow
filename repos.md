# Target Repositories

List target repositories that this central workflow may operate on.

Each repository section heading is the stable `repo-id` used in story artifacts and task plans.

Keep this file human-readable.
Do not use engineer-specific absolute local paths in committed workflow artifacts.
Local checkout paths are developer-specific and must live in local `.env`, not in this file.

## repo one

Repository name: 
Remote origin: 
Local checkout env: REPO_ONE_PATH
Default branch: main
Baseline test command: ./gradlew clean build test
