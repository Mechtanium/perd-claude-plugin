# Evidence

A passing test shows that the code runs. It does not show that the model is useful. Collect this evidence before the rework counts as ready.

1. **Reproduction.** Compute a result that the original publishes, under its own procedure, and compare the two numbers. Port a framework only with this check in place.
2. **Held-out data.** Look for test data that also choose the epoch, the hyperparameters, the features or the scaling. If the original does so, make held-out scoring the default and keep the original scoring as an option.
3. **A simple benchmark.** Compare with the simplest sensible method, such as the last value, the mean, the majority class or a linear model, on the same held-out data.
4. **Several seeds.** Report the range over at least three seeds for a model with random initial weights.

Publish weak results plainly. A model that loses to its benchmark can still be published, as long as the README and the page say so.

The rework is not ready if the original does not run, if its result cannot be reproduced or explained, if its data are missing without a sensible synthetic example, or if the licence or the data terms forbid the use. An honest refusal is a good outcome, and nothing is forked in that case.

## The report

Give the user these points at the end, each in plain text of a few sentences at most.

| Point | Content |
| --- | --- |
| Summary | The task, the method and the operations, in two or three sentences |
| Result | The published number, the reproduced number, the held-out number and the benchmark |
| Deviations | The differences from the original and their reasons, or "None" |
| Data terms | The origin and the terms of the data in the repository |
| Review notes | The points the user should check before a public listing, or the reason for a refusal |

Use the summary as the commit message of the push, after a first line `Rework OWNER/REPO into a PERD workflow`. Put the result table in the README under a heading "Evaluation".
