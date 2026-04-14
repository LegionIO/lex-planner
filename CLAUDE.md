# lex-planner: Fleet Pipeline Planning

**Level 3 Documentation**
- **Parent**: `CLAUDE.md` (monorepo root)

## Purpose

Second stage of the Fleet Pipeline. Receives assessed work items, gathers repo context (file tree, documentation, relevant source files), decomposes work into structured implementation plans using LLM structured output, and routes to the developer stage. Supports multi-solver planning (Dr. Zero pattern) when `config.planning.solvers > 1`.

**Gem**: `lex-planner`
**Version**: 0.1.0
**Namespace**: `Legion::Extensions::Planner`

## Runners

### `Runners::Planner`
- `plan(work_item:, **)` -- Gather context, generate LLM plan, validate, return planned work item
- `gather_context(work_item:, **)` -- Fetch repo file tree, docs, and relevant files; cache in Redis

## Helpers

- `Helpers::PlanSchema` -- LLM structured output schema for plans + validation
- `Helpers::SpecParser` -- Markdown spec/requirements parsing (absorbed from lex-factory)
- `Helpers::ContextGatherer` -- Fetch and cache repo context (file tree, docs, relevant files)

## Transport

- Exchange: `lex.planner` (topic, durable)
- Queue: `lex.planner.runners.planner` (durable, routing key `lex.planner.runners.planner.#`)

## Development

```bash
bundle install
bundle exec rspec
bundle exec rubocop
```
