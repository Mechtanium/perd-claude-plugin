# Environment and checks

PERD builds a workflow with Python 3.12 in the `python:3.12-slim` image. It installs the workflow's requirements first and its own worker SDK last, so the SDK's pins win. The steps below repeat that order.

## The environment

1. Create a virtual environment with Python 3.12 in `work/venv`, outside the repository. Use `uv` if it is installed, because it is faster and can fetch Python 3.12. Otherwise use Python's own `venv` module.
2. Install the package `perd-worker` in version 0.9.0 with its `page` extra, and `pytest`, both from PyPI.
3. Check that `perd_worker` and `perdlit` import.

If a project needs PyTorch, use the CPU build. The guide's page `workflows/build` shows the index line for it. With `uv`, a second index also needs the `unsafe-best-match` index strategy.

## Before the tests

Check these points in the rework, and fix the files if one fails.

- `workflow.py`, `page.py`, `perd.toml`, `requirements.txt`, the README, the changelog, `tests/conftest.py` and `tests/test_perd_checks.py` exist.
- `requirements.txt` does not name `perd-worker`, because the build adds it.
- The repository holds no symbolic links.

## The tests

Install the rework's requirements into the environment, then install `perd-worker` 0.9.0 with its `page` extra and `pytest` again, so that the SDK comes last. Run the tests from the root of the rework with the environment's Python:

```bash
python -m pytest -q tests
```

The template tests compile the operations, check `perd.toml` against the build's schema and render the page without a browser.

## The tests in PERD's image

If Docker is available, repeat the tests in a throwaway container of `python:3.12-slim`, limited to 2 CPUs and 8 GiB of memory.

1. Mount the rework read-only and copy it to `/app` inside the container, without its `.git` folder.
2. Run the rework's own `setup.sh`, if it has one.
3. Install the requirements, then the SDK and `pytest` as above.
4. Run the tests.

Pass no credentials, no environment variables and no other folders into the container.
