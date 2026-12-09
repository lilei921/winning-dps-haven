---
name: data-platform-mcp
description: Use when working with WN_Data_Platform TFS requirements, TFVC changesets, SQL script downloads, or HDW target-table DDL execution.
---

# WN_Data_Platform TFS / HDW

Use this skill for data-platform work items that need TFS lookup, TFVC changeset file download, or HDW database DDL execution.

## Defaults

| Item | Value |
|------|-------|
| TFS collection | `WN_Data_Platform` |
| TFS server | `http://tfs2018-web.winning.com.cn:8080/tfs` |
| TFS MCP code | `C:\Users\shiyi\.codex\skills\data-platform-mcp` |
| Fallback output root | `D:\Get-tfs-file` |
| HDW database | `HOSPITAL_HDW_GA2601` at `172.16.7.163:5436` |
| HDW user | `hdw60` |

Read credentials from the skill configuration, environment, or existing local helper code. Do not print tokens or passwords in final answers.

## Standard Flow

When the user asks to download files for a requirement/work item:

1. Treat the requested ID as the root work item.
2. Query the root work item and its children; requirements often have no direct changeset, while child tasks do.
3. For each candidate work item, read full relations with `$expand=all`.
4. Extract TFVC changeset IDs from `ArtifactLink` URLs shaped like `vstfs:///VersionControl/Changeset/{id}`.
5. If multiple changesets are linked, query their details and pick the latest changeset by newest `createdDate`. If `createdDate` is unavailable, use the largest changeset ID as the latest.
6. Download files from the latest changeset by default. Only include older changesets when the user explicitly asks for history, comparison, or all related changesets.
7. For the chosen latest changeset, list changed files and download every retrievable file to the requested output directory. If no directory is provided, use `D:\Get-tfs-file\{rootWorkItemId}\`.
8. Download Office and other binary files (`.xlsx`, `.xls`, `.docx`, `.zip`) as bytes with `download=true`; do not read or write them as UTF-8 text.
9. Preserve source-path traceability by writing `download-summary.json` in the output directory.
10. Report files that TFS cannot return, such as `404`, without treating them as a failure if other files downloaded.

When the user asks to execute target database table creation:

1. Execute only target-table DDL, not every SQL file in the changeset.
2. Prefer scripts whose content matches the requirement subject or target table names.
3. Extract only `CREATE TABLE IF NOT EXISTS ...;` statements for the target tables unless the user explicitly asks for indexes, constraints, comments, or all SQL.
4. Before execution, query `information_schema.tables` for the target tables.
5. Execute the extracted DDL in one transaction.
6. Query `information_schema.tables` again after execution.
7. Write `execution-summary.json` in the output directory.

If the user explicitly says to execute, that is confirmation for the requested scope. Still keep the scope narrow and avoid unrelated scripts.

## Useful Helpers

Prefer the local Node helpers in `C:\Users\shiyi\.codex\skills\data-platform-mcp\tfs-api.js` over hand-written HTTP when possible:

| Helper | Purpose |
|--------|---------|
| `getWorkItem(id)` | Read work item details |
| `getWorkItemRelations(id, direction)` | Read parent/child relations |
| `getTfvcChangesetChanges(changesetId, top)` | List every changed path in one changeset |
| `getWorkItemScripts(id)` | Get SQL scripts from linked TFVC changesets |
| `getChangesetScripts(changesetId)` | Get SQL scripts from one changeset |
| `executeHdwQuery(sql, params)` | Run one HDW query |
| `executeHdwBatch(statements, useTransaction)` | Run HDW SQL statements in a batch |

Set `TFS_DEFAULT_COLLECTION=WN_Data_Platform` when invoking helper code.

For "download all bound files" requests, start from `getTfvcChangesetChanges` and download each file path from the latest changeset by default. Use `getWorkItemScripts` only for SQL-only workflows such as DDL extraction.

When the user gives only a requirement ID and no output directory, build the default output directory as `D:\Get-tfs-file\{requirementId}\`. Keep the requirement ID from the root work item, even when the actual changeset is bound on child tasks.

When multiple child-task changesets exist, the default download result should reflect the newest changeset and therefore the newest file version. Do not merge old and new changesets into one default package.

## Safety Rules

- Download files before executing anything.
- Never execute MSSQL metadata queries against HDW unless the user explicitly asks.
- Do not execute broad ODS/HDW missing-table scripts when the user asks for the target tables only.
- Repeated `CREATE TABLE IF NOT EXISTS` is safe, but indexes, primary keys, and comments may not be idempotent; skip them unless requested.
- Use `hdw60` for HDW, not `postgres`.
- Keep final answers short: output directory, downloaded count, skipped files, executed tables, and verification result.
