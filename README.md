# eval-index

`bin/eval-index` scans a directory of local evaluation reports and writes one
static HTML page listing every run with its model name and score. Reports stay
on disk; nothing is uploaded and no network call is made.

## Quick start

```sh
git clone https://github.com/italiiqrostov/eval-index
cd eval-index
mkdir -p reports
bin/eval-index --dry-run
```

The dry run prints the page to stdout so you can check the table before
writing it to `index.html`.

## Sample output

```text
$ bin/eval-index
wrote /home/me/eval-reports/index.html (4 reports)
```

## Flags

| Flag | Default | Purpose |
| --- | --- | --- |
| `-c, --config PATH` | `config/eval-index.json` | config file to read |
| `-r, --reports-dir DIR` | `reports_dir` from config | directory to scan |
| `-o, --output PATH` | `output` from config | page destination |
| `--dry-run` | off | print the page instead of writing |
| `-h, --help` | | print usage and exit |

Relative paths in the config are resolved against the repository root, not the
current directory.

## Sample input

```text
reports/run-014.json
{"model": "small-7b", "score": 0.812, "suite": "smoke"}
```

The page shows `run-014.json`, `small-7b`, `0.812`. A report missing `model` or
`score` is still listed, with `-` in the empty column.

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | page written, or printed under `--dry-run` |
| 1 | usage error, unknown flag, or unreadable config |
| 2 | reports directory does not exist |

## Tests

```sh
bash tests/run.sh
```

The suite builds a temporary reports directory, checks the rendered rows, and
verifies both failure exit codes.
