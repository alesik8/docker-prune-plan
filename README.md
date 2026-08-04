# docker-prune-plan

Plan first, prune later. A small wrapper around `docker image prune` and
`docker container prune` that lists what would go before removing it.

```sh
./bin/docker-prune --dry-run
```
