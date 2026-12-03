#!/bin/bash
# Repair the kindnet CNI IPAM database on the minikube node.
#
# Symptom: new pods stay ContainerCreating forever and describe shows
#   FailedCreatePodSandBox: plugin type="cni-kindnet" failed (add):
#   no network configuration available: could not get IP configuration:
#   no IPs available
# even though only a handful of pod IPs are in use.
#
# Cause: kindnet's CNI plugin tracks pod IPs in a SQLite db on the node
# (/var/lib/cni-kindnet/cni.db, table `pods`, one row per allocated IP).
# Rows for pods that died without a clean CNI DEL (namespace deletes with
# --wait=false, crashloop churn, exam teardowns) are never removed, and after
# enough exam runs the /24 pod CIDR is "full" of dead allocations.
#
# Fix: delete every row whose sandbox no longer exists on the node, keeping
# the rows of live pods so no duplicate IPs get handed out. Safe to run any
# time; live pod networking is untouched (the db is only consulted for new
# allocations).
#
# Usage: ./scripts/repair-kindnet-ipam.sh [profile]   (default profile: minikube)

set -euo pipefail

PROFILE="${1:-minikube}"

if ! docker ps --format '{{.Names}}' | grep -q "^${PROFILE}$"; then
    echo "minikube container '${PROFILE}' is not running" >&2
    exit 1
fi

# Live sandbox IDs on the node (hostNetwork pods have no db row and no pod IP).
docker exec "${PROFILE}" sh -c 'crictl pods -q --state Ready 2>/dev/null' > /tmp/ckx-live-sandboxes.txt
sed -i '/^$/d' /tmp/ckx-live-sandboxes.txt
LIVE_COUNT=$(wc -l < /tmp/ckx-live-sandboxes.txt)

# Freeze scheduling so no new allocation can race the edit.
docker exec ck-x-jumphost-1 sh -c \
    'export KUBECONFIG=/home/candidate/.kube/kubeconfig; kubectl cordon '"${PROFILE}"' 2>/dev/null' || true
trap 'docker exec ck-x-jumphost-1 sh -c \
    "export KUBECONFIG=/home/candidate/.kube/kubeconfig; kubectl uncordon '"${PROFILE}"' 2>/dev/null" || true' EXIT

WORK=/tmp/ckx-kindnet-ipam
rm -rf "$WORK" && mkdir -p "$WORK"

for f in cni.db cni.db-wal cni.db-shm; do
    docker cp "${PROFILE}:/var/lib/cni-kindnet/${f}" "$WORK/${f}" 2>/dev/null || true
done

python3 - "$WORK" /tmp/ckx-live-sandboxes.txt <<'EOF'
import sqlite3, sys
work, live_path = sys.argv[1], sys.argv[2]
con = sqlite3.connect(f"{work}/cni.db")
cur = con.cursor()
# Fold the WAL into the main db so the delete is final.
cur.execute("PRAGMA wal_checkpoint(TRUNCATE)")
live = set(l.strip() for l in open(live_path) if l.strip())
rows = cur.execute("SELECT container_id, ip_address_v4 FROM pods").fetchall()
stale = [r for r in rows if r[0] not in live]
cur.executemany("DELETE FROM pods WHERE container_id = ?", [(r[0],) for r in stale])
con.commit()
print(f"ipam rows: {len(rows)} total, {len(rows) - len(stale)} live kept, {len(stale)} stale removed")
EOF

docker cp "$WORK/cni.db" "${PROFILE}:/var/lib/cni-kindnet/cni.db.new"
docker exec "${PROFILE}" sh -c \
    'cd /var/lib/cni-kindnet && cp cni.db cni.db.bak.$(date +%s) && mv cni.db.new cni.db && rm -f cni.db-wal cni.db-shm && chmod 644 cni.db'

rm -rf "$WORK" /tmp/ckx-live-sandboxes.txt
echo "kindnet IPAM repaired (${LIVE_COUNT} live sandboxes considered). Run a pod create to verify."
