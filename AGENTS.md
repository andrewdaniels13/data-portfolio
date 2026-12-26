# data-portfolio - AWS data engineering and analytics projects

Six end-to-end projects, each on a different AWS architecture and analytics stack, each written up as a Medium post; projects 1 and 2 are Medium posts only, with no folder here. [README.md](README.md) is the overview, with the table of projects and posts.

## Where things live

| Path | What it holds |
|---|---|
| `cyclistic-pipeline/` | project 3: event-driven ETL with S3, Lambda and Python |
| `cyclistic-analytics/` | project 4: RDS PostgreSQL, R and Tableau |
| `bellabeat-pipeline/` | project 5: Step Functions, EMR and PySpark |
| `bellabeat-analytics/` | project 6: Redshift Serverless, Jupyter and Looker Studio |

Each project folder has its own `README.md`; read only the one the request is about. A new project is a new folder shaped like the others, with a row in the README's table.

## Skills

No project-specific skill selected yet. For other work, use the [shared skill guide](https://github.com/andrewdaniels13/andrew/blob/main/system/skills/when.md) to select the skill for the step.

## How this repo is organized: ICM

The owner's repos are organized by ICM (Interpretable Context Methodology: the folder structure is the agent architecture), as [icm-architect](https://github.com/RinDig/icm-architect) sets it out. Use it whenever you create a new process, workflow, set of docs, agent instructions or any folder that is not source code, so the next agent or AI can follow what you made:

- `AGENTS.md` at the root stays small and only routes. A tool that reads another file name gets a one-line pointer to it (`CLAUDE.md` holds `@AGENTS.md`), never a second copy.
- One folder, one job. A folder that holds a process or a kind of document says what it is for in a `CONTEXT.md`: Inputs (exact paths), Process (numbered steps), Outputs, Check.
- Steps that run in order are numbered folders (`01_<name>/`, `02_<name>/`); each step's output is the next one's input.
- Stable reference (rules, templates, schemas) is kept apart from what each run produces.
- Every step ends at a check, by a person or a script; a failed check stops the run and is reported.
- One home per fact: link to it, don't copy it. A generated index is rebuilt by its script, never edited by hand.
- Anything new is a copy of a template; a new kind of thing gets its template first.

Source code keeps the layout its language and framework expect, and where a rule elsewhere in this file is more specific, that rule wins. To design something new or restructure a folder, follow icm-architect's `SKILL.md` (Build or Restructure mode, then its walk test); the owner's `andrew` repo keeps a copy at `system/skills/icm-architect/`.

## Check

This repo is public. Before a change is pushed, a person reads it, and nothing in it holds a key, an account number or a private address.
