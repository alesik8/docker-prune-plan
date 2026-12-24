# docker-prune-plan

A tiny wrapper around `docker image prune` and `docker container prune` that
shows the plan first. I kept running the real commands half asleep and
deleting things I still wanted, so now the list comes before the delete.

## What it does

- collects dangling image IDs and exited container IDs
- prints them as a plain list with a count per group
- asks for one yes/no confirmation before removing anything
- answering N aborts and leaves everything in place
- `--dry-run` stops after printing, `--yes` skips the prompt
- reads defaults from `config/prune.json`

## Usage

```sh
./bin/docker-prune --dry-run
./bin/docker-prune
./bin/docker-prune --yes --config config/prune.json
```

The dry run prints a plan and stops:

```
dangling images: 2
  3f2a91c4d0b1
  8c1de77a4e02
exited containers: 1
  b71c9e0aa4d5
remove 3 item(s)? [y/N]
```

## Config

`config/prune.json` is deliberately flat:

```json
{
  "confirm": "ask",
  "containers": true,
  "images": true
}
```

Set `confirm` to `never` to skip the prompt. Turning `images` or
`containers` off leaves that group alone.

## Caveats and tests

- only dangling images and exited containers, nothing else
- no scheduling or logging; the config reader is grep-ish, so keep it flat
- run `bash tests/test_prune.sh` for the checks
