# The rework

Put these files at the root of the repository. Keep the files of the original in their folders, with its licence file untouched.

| File | Content |
| --- | --- |
| `workflow.py` | The operations, on the registry `from perd_worker import workflow` |
| a module with a fitting name | The method itself, importable without PERD |
| `page.py` | The page, written with perdlit |
| `perd.toml` | The compute class and the Store listing, from the template in `references/templates.md` |
| `requirements.txt` | The dependencies, pinned, without `perd-worker` |
| `setup.sh` | System packages through apt, only if a dependency needs them |
| `README.md` | The description of the workflow, shown in the Store |
| `CHANGELOG.md` | One entry for version 0.1.0 |
| `tests/` | The two template tests unchanged, plus tests of the method and the operations |

Copy the original's README to `docs/UPSTREAM_README.md` and its `requirements.txt`, if any, to `docs/UPSTREAM_requirements.txt`, then write the new ones in their place. Leave `.github/` alone. Add no symbolic links and no submodules.

[Mechtanium/perd-ga-tcn-lstm](https://github.com/Mechtanium/perd-ga-tcn-lstm) and [Mechtanium/perd-typewell-monte-carlo](https://github.com/Mechtanium/perd-typewell-monte-carlo) are finished examples with all of these files.

## Operations

- Use the four decorators `@workflow.unary`, `@workflow.input_stream`, `@workflow.output_stream` and `@workflow.bi_di`. Annotate all parameters and the result.
- Arguments and results are `float`, `int`, `str`, `bool` or `bytes`. Streams carry tuples of them, as in `WorkflowStreamOutput[int, float]`. Pass a table as CSV text in a `str`, a file as `bytes` and a nested structure as JSON text.
- Parameter names do not start with an underscore. There are no `*args` and no `**kwargs`.
- Importing `workflow.py` must not train, download or read data. Import heavy packages inside the functions that need them, because the page imports `workflow.py` too.
- Workspaces have no internet access at run time. Everything must come with the repository, the requirements or the call.
- Run long computations in a thread and stream their progress, so the worker stays responsive.
- Check the arguments, and raise `ValueError` with a message that names the problem and the fix.
- Accept the user's own data in the format the method expects (CSV text or file bytes), and document that format in the README and on the page. Also offer a small bundled or synthetic example, so a first run needs no upload.

## The page

Put the inputs in `pl.sidebar` and the results beside them. `pl.button(label, callable=operation, kwargs={...}, key=...)` returns a run, and `pl.metric`, `pl.line_chart`, `pl.feed` and `pl.progress` draw its answers as they arrive. Give widgets a `key`. State the expected run time next to the button. Show the benchmark beside the result of the model.

## Compute class

| Class | Machine | Use |
| --- | --- | --- |
| `small` | 2 vCPU, 8 GiB | The default |
| `medium` | 4 vCPU, 16 GiB | Measured need for more memory or cores |
| `large` | 8 vCPU, 32 GiB | Measured need only |
| `gpu_t4` | 4 vCPU, 16 GiB, NVIDIA T4 | Training that is impractical on a CPU |

Measure the run time and the peak memory of the main operation, and write both in a comment in `perd.toml`. Use CPU-only torch wheels on the CPU classes, with the CPU index line that the guide's page `workflows/build` shows and `torch==2.10.0` in `requirements.txt`.

## Files the GitHub connector can push

`push_files` carries text. Keep the rework to text files: code, Markdown, TOML, CSV and JSON. A small sample of data as CSV text is fine. For model weights, prefer training inside the operation with a short default, or a weights file the original already holds in its history. If a binary file is unavoidable, tell the user before step 7: they can add it themselves with git, or you can leave it out.

Keep the whole push below about 5 MB and single files below about 1 MB.
