#!/usr/bin/env bash
# Does an open connection keep a group awake on Azure Container Apps?
#
# Creates one group in a resource group that already exists, enters it as a player
# and stands still for longer than Azure waits before switching off; then leaves,
# watches it go to sleep and times a new entry. Removes what it created, always.
#
#   IMAGE           the host image, readable by anyone
#   RESOURCE_GROUP  an existing resource group used for nothing else
#   STAY            seconds to stay inside, 900 by default (Azure waits 300)
#
# In GitHub Actions it signs in by itself with the identity of the workflow. By
# hand, run `az login` first.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
: "${IMAGE:?}" "${RESOURCE_GROUP:?}"
name=veil-trial
stay="${STAY:-900}"
asleep_within="${ASLEEP_WITHIN:-1200}"
step="${POLL:-20}"
work="$(mktemp -d)"
summary="${GITHUB_STEP_SUMMARY:-/dev/stdout}"
created=

# The token of a workflow is short-lived: a new one before every phase.
sign_in() {
    if [ -z "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ]; then return; fi
    local token
    token="$(curl -sSf -H "Authorization: bearer $ACTIONS_ID_TOKEN_REQUEST_TOKEN" \
        "$ACTIONS_ID_TOKEN_REQUEST_URL&audience=api://AzureADTokenExchange" | python3 -c 'import json,sys; print(json.load(sys.stdin)["value"])')"
    echo "::add-mask::$token"
    if ! az login --service-principal --username "$AZURE_CLIENT_ID" --tenant "$AZURE_TENANT_ID" --federated-token "$token" --output none; then
        echo "Azure refused the sign-in. The federated credential must have exactly this subject:"
        python3 -c 'import base64,json,sys; body=sys.argv[1].split(".")[1]; print(json.loads(base64.urlsafe_b64decode(body+"=="))["sub"])' "$token"
        return 1
    fi
    az account set --subscription "$AZURE_SUBSCRIPTION_ID"
}

remove() {
    local code=$?
    trap - EXIT
    rm -rf "$work"
    if [ -n "$created" ]; then
        echo "Removing the trial"
        sign_in || true
        az containerapp delete --name "$name" --resource-group "$RESOURCE_GROUP" --yes --output none || true
        if ! az containerapp env delete --name "$name" --resource-group "$RESOURCE_GROUP" --yes --output none; then
            echo "Attenzione: non sono riuscito a togliere \`$name\` dal gruppo di risorse. Va eliminato a mano." >>"$summary"
            code=1
        fi
    fi
    exit "$code"
}
trap remove EXIT

replicas() {
    az containerapp replica list --name "$name" --resource-group "$RESOURCE_GROUP" --query 'length(@)' --output tsv
}

# enter SECONDS POKE LOG: a player who goes in and stands still.
enter() {
    ECHOES_STAY="$1" ECHOES_POKE="$2" timeout "$(($1 + 600))" \
        godot --headless --script res://tests/stay.gd -- --join --private >"$3" 2>&1 || true
    grep STAY "$3" || tail -20 "$3"
}
field() { sed -n "s/.*END .*$2=\([0-9.]*\).*/\1/p" "$1"; }

sign_in
if az containerapp env show --name "$name" --resource-group "$RESOURCE_GROUP" --output none 2>/dev/null; then
    echo "$name already exists in $RESOURCE_GROUP: another trial is running, or was left behind."
    exit 1
fi

# The address is known only afterwards: the roster holds no address, invites do.
python3 scripts/invitations.py wss://trial.invalid:443 "$work/session"
python3 - "$IMAGE" "$work/session/roster.cfg" >"$work/parameters.json" <<'PY'
import json
import pathlib
import sys
values = {'image': sys.argv[1], 'roster': pathlib.Path(sys.argv[2]).read_text()}
print(json.dumps({
    '$schema': 'https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#',
    'contentVersion': '1.0.0.0',
    'parameters': {key: {'value': value} for key, value in values.items()},
}))
PY
created=1
address="$(az deployment group create --name "$name" --resource-group "$RESOURCE_GROUP" \
    --template-file server/azure.json --parameters "@$work/parameters.json" \
    --query properties.outputs.address.value --output tsv)"
test -n "$address"
ECHOES_INVITE="$(sed "s/trial\.invalid/$address/" "$work/session/invite-1.txt")"
export ECHOES_INVITE
if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "::add-mask::${ECHOES_INVITE##*-}"; fi

echo "Standing still inside for $stay s"
enter "$stay" 0 "$work/still"
drops="$(field "$work/still" drops)"
poked=
if [ "${drops:-0}" != 0 ]; then
    echo "It did not hold. Again, with one plain request a minute"
    sign_in
    sleep 25 # The seat stays reserved for 20 seconds to whoever dropped.
    enter "$stay" 60 "$work/poked"
    poked="$(field "$work/poked" drops)"
fi

echo "Out. Waiting for it to go to sleep"
sign_in
SECONDS=0
slept=
while [ "$SECONDS" -lt "$asleep_within" ]; do
    if [ "$(replicas)" = 0 ]; then slept=$SECONDS; break; fi
    sleep "$step"
done
wake=
if [ -n "$slept" ]; then
    echo "Asleep after $slept s. Knocking again"
    enter 10 0 "$work/wake"
    wake="$(field "$work/wake" entry)"
fi

{
    echo "## Prova di un gruppo su Azure"
    echo
    if [ "$drops" = 0 ]; then
        echo "**La connessione aperta tiene acceso il gruppo**: $stay secondi dentro senza cadute."
    elif [ -z "$drops" ]; then
        echo "**Il giocatore non è rimasto dentro**: vedi il registro."
    elif [ "$poked" = 0 ]; then
        echo "**Da sola la connessione non basta** (cadute: $drops), ma con una richiesta al minuto il gruppo resta acceso."
    else
        echo "**La connessione cade** (cadute: $drops da sola, ${poked:-?} con una richiesta al minuto)."
    fi
    echo
    if [ -n "$slept" ]; then
        echo "- Uscito l'ultimo giocatore, si è spento dopo circa $slept secondi."
        echo "- Rientrare da spento ha richiesto ${wake:-?} secondi."
    else
        echo "- Uscito l'ultimo giocatore, dopo $asleep_within secondi era ancora acceso."
    fi
} >>"$summary"
test "$drops" = 0 || test "$poked" = 0
test -n "$slept"
test -n "$wake"
