#!/usr/bin/bash
# usage: ./scale.sh 5


N="${1:?Usage: $0 <number_of_nodes>}"
IMAGE="images:ubuntu/24.04"


# launch all instances 
for i in $(seq 1 "$N"); do
  incus launch "$IMAGE" "node${i}" &
done
wait


# wait until every instance has an ipv4 address
for i in $(seq 1 "$N"); do
  until [ -n "$(incus list "node${i}" -c 4 --format csv | cut -d' ' -f1)" ]; do
    sleep 2
  done
done


# print name-to-IP table
printf "%-8s %s\n" "NAME" "IPV4"
for i in $(seq 1 "$N"); do
  ip=$(incus list "node${i}" -c 4 --format csv | cut -d' ' -f1)
  printf "%-8s %s\n" "node${i}" "$ip"
done
