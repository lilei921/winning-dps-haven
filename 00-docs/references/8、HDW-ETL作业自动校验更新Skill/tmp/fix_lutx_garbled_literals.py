from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LUNG_DIR = ROOT / "runs" / "basedata_org_isdel_fix_20260706" / "fixed_source" / "lung"

HEADERS = {
    "LUTX_QCTAG_FOLLOWUP_60.sql": [
        "-- ============================================================",
        "-- LUTX_QCTAG_FOLLOWUP 抽取脚本",
        "-- 专业: 肺脏移植技术",
        "-- 目标表: public.LUTX_QCTAG_FOLLOWUP (肺脏移植技术_术后随访报告)",
        "-- 数据源: HDW ods schema -> public",
        "-- 规则: 主临时表 UNION 增量捕获 ${TIMESTAMP}；tmp_99_final；DELETE USING；INSERT INTO public",
        "-- flag 值域：98175=是，98176=否",
        "-- FIELD_GAPS: survival text proxy；LUTX_REG upload proxy",
        "-- ============================================================",
    ],
    "LUTX_QCTAG_FU_PLAN_60.sql": [
        "-- ============================================================",
        "-- LUTX_QCTAG_FU_PLAN 抽取脚本",
        "-- 专业: 肺脏移植技术",
        "-- 目标表: public.LUTX_QCTAG_FU_PLAN (肺脏移植技术_术后随访计划)",
        "-- 数据源: HDW ods schema -> public",
        "-- 规则: 主临时表 UNION 增量捕获 ${TIMESTAMP}；tmp_99_final；DELETE USING；INSERT INTO public",
        "-- flag 值域：98175=是，98176=否",
        "-- FIELD_GAPS: FU_ENC_* uses followup record_code proxy",
        "-- ============================================================",
    ],
    "LUTX_QCTAG_SURG_RPT_60.sql": [
        "-- ============================================================",
        "-- LUTX_QCTAG_SURG_RPT 抽取脚本",
        "-- 专业: 肺脏移植技术",
        "-- 目标表: public.LUTX_QCTAG_SURG_RPT (肺脏移植技术_手术执行报告)",
        "-- 数据源: HDW ods schema -> public",
        "-- 规则: 主临时表 UNION 增量捕获 ${TIMESTAMP}；tmp_99_final；DELETE USING；INSERT INTO public",
        "-- flag 值域：98175=是，98176=否",
        "-- ODS: inp_surgical_plan + exam_report + EMR proxy；LUTX_REG upload/score proxy",
        "-- ============================================================",
    ],
}

REPLACEMENTS = {
    "WHEN '1' THEN '????'": "WHEN '1' THEN '一级手术'",
    "WHEN '2' THEN '????'": "WHEN '2' THEN '二级手术'",
    "WHEN '3' THEN '????'": "WHEN '3' THEN '三级手术'",
    "WHEN '4' THEN '????'": "WHEN '4' THEN '四级手术'",
    "WHEN '1' THEN 'I???'": "WHEN '1' THEN 'I类切口'",
    "WHEN '2' THEN 'II???'": "WHEN '2' THEN 'II类切口'",
    "WHEN '3' THEN 'III???'": "WHEN '3' THEN 'III类切口'",
    "WHEN '4' THEN 'IV???'": "WHEN '4' THEN 'IV类切口'",
    "ARRAY['%??%', '%??%', '%???%', '%?????%']": "ARRAY['%再灌注%', '%复灌%', '%再通%', '%血运重建%']",
    "ARRAY['%??%??%', '%????%', '%???%']": "ARRAY['%肺脏移植%', '%肺移植%', '%单侧肺%', '%双侧肺%']",
    "ARRAY['%DBS%', '%??????%']": "ARRAY['%DBS%', '%脑深部电刺激%']",
    "ARRAY['%?%??%', '%???%']": "ARRAY['%肾穿刺%', '%肾活检%']",
}


def replace_header(text: str, filename: str) -> str:
    marker = "DROP TABLE IF EXISTS"
    idx = text.find(marker)
    if idx < 0:
        raise RuntimeError(f"{filename}: cannot find first DROP TABLE marker")
    return "\n\n".join(HEADERS[filename]) + "\n\n" + text[idx:]


def main() -> int:
    summary = []
    for filename in sorted(HEADERS):
        path = LUNG_DIR / filename
        text = path.read_text(encoding="utf-8")
        text = replace_header(text, filename)
        counts = {}
        for old, new in REPLACEMENTS.items():
            count = text.count(old)
            if count:
                text = text.replace(old, new)
                counts[old] = count
        path.write_text(text, encoding="utf-8")
        summary.append({"file": str(path), "replacementCounts": counts})
    for item in summary:
        print(item)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
