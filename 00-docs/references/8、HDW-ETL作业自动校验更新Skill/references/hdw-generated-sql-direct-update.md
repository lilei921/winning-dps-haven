# HDW 生成脚本直接更新 DF 子转换

用于用户要求“把刚生成/修复的 HDW 抽取脚本更新到 DF 上面作业对应子转换”时。

## 固定流程

1. 先在 HDW 生成项目中完成脚本生成和校验：
   - `python -X utf8 scripts/generate_<subject>_hdw_sql.py`
   - `python -X utf8 scripts/apply_source_schema_routing.py <output-dir>`
   - `python -X utf8 scripts/validate_hdw_etl_sql.py <output-dir-or-sql>`
   - 数据库可连接时，在事务中替换 `${TIMESTAMP}` 后执行并 `ROLLBACK`。
2. 使用 `scripts/df_update_hdw_output_sql.py` 从本地 HDW 输出目录直接准备 DF 更新源并生成更新计划。
3. 先不带 `--execute` 做 dry-run，确认：
   - `planned` 等于预期子转换数
   - `changed` 合理
   - `emptyScripts` 为空
   - `skipped` 为空
4. 再带 `--execute` 写入 DF。
5. 必须读取 `save_result.json` 和 `verify_result.json`，确认：
   - `failed` 为空
   - `mismatched` 为空
   - `verified` 数量等于保存数量

## 推荐命令

通过父作业 ID 更新整个专业：

```bash
python -B scripts/df_update_hdw_output_sql.py --output-dir "C:\path\to\hdw-etl-generator\output\神经系统专业" --job-id 501348867435390979 --stamp neu_YYYYMMDD_fix
python -B scripts/df_update_hdw_output_sql.py --output-dir "C:\path\to\hdw-etl-generator\output\神经系统专业" --job-id 501348867435390979 --stamp neu_YYYYMMDD_fix_exec --execute
```

只更新指定子转换：

```bash
python -B scripts/df_update_hdw_output_sql.py --output-dir "C:\path\to\output\专业目录" --job-id <parent_job_id> --transform-name NEU_QCTAG_INP_CAS_60 --stamp cas_fix
python -B scripts/df_update_hdw_output_sql.py --output-dir "C:\path\to\output\专业目录" --job-id <parent_job_id> --transform-name NEU_QCTAG_INP_CAS_60 --stamp cas_fix_exec --execute
```

## 匹配规则

- DF 子转换名通常为 `<目标表>_60`，本地生成文件通常为 `<目标表>.sql`。
- 工具默认把 `_60` 后缀去掉后匹配本地 SQL；也支持同名 `<子转换名>.sql`。
- 如需其他后缀，用 `--strip-suffix <suffix>` 追加。
- 工具会先导出当前 DF 子转换清单和 SQL 备份，再准备 `manifest.json` 和本地 SQL 副本。

## 安全约束

- 不要直接跳过 dry-run。
- 不要手工改 DF 父流程画布；本流程只覆盖子转换唯一 `ExecuteScript.script`。
- 任何本地 SQL 为空都会在计划中暴露为 `newEmpty=true`，执行前必须人工确认。
- 如果找不到本地生成 SQL，工具会写 `missing_sql.json` 并停止，不允许猜测目标文件。
- 完成后必须向用户报告 update 目录、保存数量、回读匹配数量和未完成的验证项。
