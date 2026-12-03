#!/bin/bash

# Validate CronJob ticker schedule, history limits and starting deadline.

if ! kubectl get cronjob ticker -n q07 > /dev/null 2>&1; then
    echo "Error: CronJob ticker does not exist in namespace q07"
    exit 1
fi

SCH=$(kubectl get cronjob ticker -n q07 -o jsonpath='{.spec.schedule}' 2> /dev/null)
OKL=$(kubectl get cronjob ticker -n q07 -o jsonpath='{.spec.successfulJobsHistoryLimit}' 2> /dev/null)
FLL=$(kubectl get cronjob ticker -n q07 -o jsonpath='{.spec.failedJobsHistoryLimit}' 2> /dev/null)
SDL=$(kubectl get cronjob ticker -n q07 -o jsonpath='{.spec.startingDeadlineSeconds}' 2> /dev/null)

if [ "$SCH" != "*/2 * * * *" ]; then echo "Error: schedule is '$SCH', expected */2 * * * *"; exit 1; fi
if [ "$OKL" != "2" ] || [ "$FLL" != "1" ]; then echo "Error: history limits are $OKL/$FLL, expected 2/1"; exit 1; fi
if [ "$SDL" != "30" ]; then echo "Error: startingDeadlineSeconds is '$SDL', expected 30"; exit 1; fi

echo "Success: CronJob ticker has the required schedule, history limits and starting deadline"
exit 0
