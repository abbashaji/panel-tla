# TLA+ tests for cell ownership (I-001)

Final: yes

| id | title | depends on | outputs |
|---|---|---|---|
| C-001 | Add the cell ownership model and TLC runner |  | spec/Cell.tla, spec/Cell.cfg, spec/CellFixed.cfg, scripts/tlc.sh |
| C-002 | Model the retry of a lost write |  | spec/Retry.tla, spec/Retry.cfg, spec/RetryBroken.cfg |
| C-003 | Explain the models and their limits in the README |  | README.md |
