#!/bin/bash
# Post-setup verification for Exam 10 (ckad-010).
#
# Asserts the INITIAL STATE each task text promises: resources that must
# exist, clean slates that must be free, and task files that must (not) be
# present. Run by prepare-exam-env.sh after the q*_setup.sh scripts; it is
# the safety net that catches a setup script which "completed" without
# producing the promised state (e.g. a kubectl apply silently rejected while
# its namespace was being terminated).
#
# Prints one line per failed check and exits non-zero if any check failed.

set -u

FAILURES=0

fail() {
  echo "FAIL [$1]: $2"
  FAILURES=$((FAILURES+1))
}

# Namespace exists and is Active
ns_active() {
  [ "$(kubectl get ns "$1" -o jsonpath='{.status.phase}' 2>/dev/null)" = "Active" ]
}

# Exact resource count with a label selector in a namespace
count_labeled() {
  kubectl get "$1" -n "$2" -l "$3" --no-headers 2>/dev/null | wc -l | tr -d ' '
}

# Deployment's desired replica count
replicas() {
  kubectl get deploy "$1" -n "$2" -o jsonpath='{.spec.replicas}' 2>/dev/null
}

### Q1 - ConfigMap housekeeping
ns_active pine-project1 || fail q1 "namespace pine-project1 not Active"
ns_active pine-project2 || fail q1 "namespace pine-project2 not Active"
[ "$(count_labeled configmap pine-project1 purpose=cache)" -ge 1 ] || fail q1 "no ConfigMaps with purpose=cache in pine-project1"
[ "$(count_labeled configmap pine-project2 purpose=expired)" -ge 1 ] || fail q1 "no ConfigMaps with purpose=expired in pine-project2 (the delete task has nothing to delete)"
[ -d /course/1 ] || fail q1 "/course/1 missing"
[ -e /course/1/cf-count ] && fail q1 "/course/1/cf-count should not exist before the candidate writes it"

### Q2 - create pod1, clean slate
kubectl get pod pod1 -n default &>/dev/null && fail q2 "pod pod1 already exists in default"
[ -e /course/2/pod1-status-command.sh ] && fail q2 "/course/2/pod1-status-command.sh should not exist before the candidate writes it"

### Q3 - 16 pods with type labels in oak
ns_active oak || fail q3 "namespace oak not Active"
oak_total=$(kubectl get pods -n oak --no-headers 2>/dev/null | wc -l | tr -d ' ')
[ "$oak_total" = "16" ] || fail q3 "expected 16 pods in oak, found $oak_total"
[ "$(count_labeled pod oak type=worker)" = "9" ] || fail q3 "expected 9 pods with type=worker in oak"
[ "$(count_labeled pod oak type=runner)" = "4" ] || fail q3 "expected 4 pods with type=runner in oak"
[ "$(count_labeled pod oak protected=true)" = "0" ] || fail q3 "pods in oak must not carry the protected label before the task"

### Q4 - helm releases in birch
ns_active birch || fail q4 "namespace birch not Active"
helm -n birch list -q 2>/dev/null | grep -qx internal-issue-report-apiv1 || fail q4 "release internal-issue-report-apiv1 missing"
helm -n birch list -q 2>/dev/null | grep -qx internal-issue-report-apiv2 || fail q4 "release internal-issue-report-apiv2 missing"
helm -n birch list -q 2>/dev/null | grep -qx internal-issue-report-app || fail q4 "release internal-issue-report-app missing"
helm -n birch list --pending -q 2>/dev/null | grep -qx internal-issue-report-daniel || fail q4 "release internal-issue-report-daniel not in pending state"
helm -n birch list -a -q 2>/dev/null | grep -qx internal-issue-report-apache && fail q4 "release internal-issue-report-apache must not exist before the candidate installs it"

### Q5 - namespace aspen
ns_active aspen || fail q5 "namespace aspen not Active"

### Q6 - create pod6, clean slate
kubectl get pod pod6 -n default &>/dev/null && fail q6 "pod pod6 already exists in default"

### Q7 - HPA task files
ns_active cherry || fail q7 "namespace cherry not Active"
kubectl get deploy cherry-app -n cherry &>/dev/null || fail q7 "deployment cherry-app missing in cherry"
[ -f /course/7/hpa.yaml ] || fail q7 "/course/7/hpa.yaml missing"
[ "$(kubectl get hpa hpa-cherry -n cherry --no-headers 2>/dev/null | wc -l | tr -d ' ')" = "0" ] || fail q7 "an HPA already exists in cherry before the candidate applies one"

### Q8 - rollback target
kubectl get deploy api-new-c32 -n aspen &>/dev/null || fail q8 "deployment api-new-c32 missing in aspen"

### Q9 - broken Service to fix
kubectl get svc manager-api-svc -n pine &>/dev/null || fail q9 "service manager-api-svc missing in pine"
kubectl get deploy manager-api-deployment -n pine &>/dev/null || fail q9 "deployment manager-api-deployment missing in pine"

### Q10 - namespace elm + output dir
ns_active elm || fail q10 "namespace elm not Active"
[ -d /course/10 ] || fail q10 "/course/10 missing"
[ -e /course/10/service_test.html ] && fail q10 "/course/10/service_test.html should not exist before the candidate writes it"
[ -e /course/10/service_test.log ] && fail q10 "/course/10/service_test.log should not exist before the candidate writes it"

### Q11 - env var Deployment
kubectl get deploy walnut-app -n walnut &>/dev/null || fail q11 "deployment walnut-app missing in walnut"
kubectl get configmap walnut-config -n walnut &>/dev/null && fail q11 "configmap walnut-config must not exist before the candidate creates it"

### Q12 - pre-created PV only
kubectl get pv maple-project-mapleflower-pv &>/dev/null || fail q12 "persistentvolume maple-project-mapleflower-pv missing"
ns_active maple || fail q12 "namespace maple not Active"
kubectl get pvc maple-project-mapleflower-pvc -n maple &>/dev/null && fail q12 "pvc maple-project-mapleflower-pvc must not exist before the candidate creates it"
kubectl get deploy project-mapleflower -n maple &>/dev/null && fail q12 "deployment project-mapleflower must not exist before the candidate creates it"

### Q13 - network policy targets
kubectl get deploy api -n cedar &>/dev/null || fail q13 "deployment api missing in cedar"
kubectl get deploy frontend -n cedar &>/dev/null || fail q13 "deployment frontend missing in cedar"
kubectl get networkpolicy np1 -n cedar &>/dev/null && fail q13 "networkpolicy np1 must not exist before the candidate creates it"

### Q14 - pod secret-handler + task files
kubectl get pod secret-handler -n willow &>/dev/null || fail q14 "pod secret-handler missing in willow"
[ -f /course/14/secret-handler.yaml ] || fail q14 "/course/14/secret-handler.yaml missing"
[ -f /course/14/secret2.yaml ] || fail q14 "/course/14/secret2.yaml missing"
[ -e /course/14/secret-handler-new.yaml ] && fail q14 "/course/14/secret-handler-new.yaml should not exist before the candidate writes it"
kubectl get secret secret1 -n willow &>/dev/null && fail q14 "secret secret1 must not exist before the candidate creates it"

### Q15 - constrained namespace cedar-limited
ns_active cedar-limited || fail q15 "namespace cedar-limited not Active"
kubectl get limitrange cedar-bounds -n cedar-limited &>/dev/null || fail q15 "limitrange cedar-bounds missing in cedar-limited"
kubectl get resourcequota cedar-quota -n cedar-limited &>/dev/null || fail q15 "resourcequota cedar-quota missing in cedar-limited"
[ "$(replicas reporter cedar-limited)" = "2" ] || fail q15 "deployment reporter should have 2 replicas in cedar-limited"
cedar_pods=$(kubectl get pods -n cedar-limited --no-headers 2>/dev/null | grep -c Running)
[ "$cedar_pods" = "2" ] || fail q15 "expected 2 Running reporter pods in cedar-limited, found $cedar_pods"

### Q16 - cleaner deployment + task file
ns_active fir || fail q16 "namespace fir not Active"
kubectl get deploy cleaner -n fir &>/dev/null || fail q16 "deployment cleaner missing in fir"
[ "$(replicas cleaner fir)" = "2" ] || fail q16 "deployment cleaner should have 2 replicas in fir"
[ -f /course/16/cleaner.yaml ] || fail q16 "/course/16/cleaner.yaml missing"
[ -e /course/16/cleaner-new.yaml ] && fail q16 "/course/16/cleaner-new.yaml should not exist before the candidate writes it"

### Q17 - kustomize canaries
[ "$(replicas current tea-one)" = "3" ] || fail q17 "deployment current should have 3 replicas in tea-one"
[ "$(replicas canary tea-one)" = "1" ] || fail q17 "deployment canary should have 1 replica in tea-one"
[ "$(replicas current tea-two)" = "10" ] || fail q17 "deployment current should have 10 replicas in tea-two"
kubectl get deploy canary -n tea-two &>/dev/null || fail q17 "deployment canary missing in tea-two"
[ -f /course/17/tea-one/kustomization.yaml ] || fail q17 "/course/17/tea-one/kustomization.yaml missing"
[ -f /course/17/tea-two/prod/kustomization.yaml ] || fail q17 "/course/17/tea-two/prod/kustomization.yaml missing"

if [ "$FAILURES" -gt 0 ]; then
  echo "verify_setup: $FAILURES check(s) failed - exam environment does not match the promised initial state"
  exit 1
fi
echo "verify_setup: all initial-state checks passed"
exit 0
