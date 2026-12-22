
#!/bin/bash

set -a
source .env
set +a

command=$1
name=$2

case "$command" in
  up)
    migrate -path migrations -database "$DATABASE_URL" up
    ;;

  down)
    count=${name:-1}
    read -p "Rollback $count migration(s)? [y/N] " confirm

    if [[ "$confirm" == "y" ]]; then
      migrate -path migrations -database "$DATABASE_URL" down "$count"
    fi
    ;;

  create)
    migrate create -ext sql -dir migrations -seq "$name"
    ;;

  force)
    migrate -path migrations -database "$DATABASE_URL" force "$name"
    ;;

  *)
    echo "Usage: ./scripts/migrate.sh {up|down|create|force}"
    exit 1
    ;;
esac
