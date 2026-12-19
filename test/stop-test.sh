#!/bin/bash
# test/stop-test.sh IMAGE: the node hears the stop signal and closes its
# database. Without that every update waits for minutes and then kills it.
IMAGE=$1 C=avalanche-stop-test FAILED=0
trap 'docker rm -f $C >/dev/null 2>&1' EXIT
ok() { if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1: $2, expected $3"; FAILED=1; fi; }
answers() { docker exec $C curl -s -m 2 -o /dev/null http://localhost:9650/ext/info; }
for round in "during the start" "while the node is running"; do
  docker rm -f $C >/dev/null 2>&1; docker run -d --name $C "$IMAGE" >/dev/null
  if [ "$round" = "while the node is running" ]; then
    for i in $(seq 1 180); do answers && break; sleep 0.5; done
    answers || { echo "FAIL  the node never answered"; FAILED=1; }
  else # supervisord itself needs a moment until it listens to signals
    for i in $(seq 1 100); do docker logs $C 2>&1 | grep -q "supervisord started" && break; sleep 0.1; done
  fi
  S=$(date +%s); docker stop -t 90 $C >/dev/null; T=$(( $(date +%s) - S ))
  ok "stopped $round (after $T s): exit code" "$(docker inspect -f '{{.State.ExitCode}}' $C)" 0
  ok "the node closed by itself" "$(docker logs $C 2>&1 | grep -c "killing 'main'")" 0
done
exit $FAILED
