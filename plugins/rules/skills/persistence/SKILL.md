---
name: persistence
description: The owner's rules for storing data - audit fields on every record, database work behind repositories, and soft delete, tenancy and other cross-cutting concerns applied once. Load before designing, writing or reviewing a database schema, table, migration, entity or model, repository, ORM or query code, or before choosing how a service persists data. Not for UI, infrastructure or in-memory code that stores nothing.
---

# Storing data

These rules hold for every store a project owns. The reasons, prior art, and the questions a
builder answers and a reviewer tests are in the `rules:owner-design` entries of the same names.
Related: `rules:owner-design` §One source of truth per piece of state.

## Every persisted record carries audit fields

Owner, 2026-10-24: "Having a 'who created this' is such a natural aspect of good database design
that it should have been there from the start".

- Each record says who created it and when, and who last changed it and when.
- The four fields are the record's own columns, written by the persistence layer. They are never
  derived from other data (permissions, history, logs).
- An append-only event table meets this through its rows: one event, its actor and time.

## Persistence lives behind repositories

Owner, 2026-10-24: "all db operations should be contained within data/repository/ORM/ODM layers
backed by soft-delete libraries".

- All database work sits in the infrastructure layer's repositories: one per aggregate, behind an
  interface, built on an ORM, ODM or query-builder.
- The domain layer uses the repositories, never the database.
- Cross-cutting persistence concerns (soft delete, audit-field stamping, tenancy filters) are
  applied once in that layer, by an established library or the ORM's own feature (global query
  filters, scopes, soft-delete plugins), never hand-written per query.
- Soft delete is valid where it fits. Owner, 2026-10-24: "Soft delete is allowed, where
  appropriate. Don't preclude the technique."
