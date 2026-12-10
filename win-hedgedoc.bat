@echo off

set DOCKER_COMPOSE_FILE_NAME=docker-compose-hedgedoc.yml
set URL=http://localhost:3000

call bin\docker_simple.bat

pause
