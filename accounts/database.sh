#!/usr/bin/env bash
# A throwaway SQL Server on this machine, the same language as Azure SQL:
#   eval "$(bash accounts/database.sh)"   sets SQL for the tests and local.mjs
#   bash accounts/database.sh --stop      throws it away
set -euo pipefail
name=veil-database
if [[ "${1:-}" == --stop ]]; then docker rm -f "$name" >/dev/null; exit 0; fi
if [[ -z "$(docker ps -q -f "name=^$name$")" ]]; then
	docker rm -f "$name" >/dev/null 2>&1 || true
	docker run -d --name "$name" -p 127.0.0.1:0:1433 -e ACCEPT_EULA=Y -e MSSQL_PID=Developer \
		-e "MSSQL_SA_PASSWORD=Aa1-$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')" mcr.microsoft.com/mssql/server:2022-latest >/dev/null
fi
port=$(docker port "$name" 1433/tcp | head -1 | sed 's/.*://')
password=$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$name" | sed -n 's/^MSSQL_SA_PASSWORD=//p')
for _ in {1..60}; do
	docker logs "$name" 2>&1 | grep -q 'SQL Server is now ready for client connections' && break
	sleep 1
done
echo "export SQL='Server=127.0.0.1,$port;Database=master;User Id=sa;Password=$password;Encrypt=true;TrustServerCertificate=true'"
