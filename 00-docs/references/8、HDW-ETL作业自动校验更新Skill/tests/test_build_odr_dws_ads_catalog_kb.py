import json
import pathlib
import sys
import tempfile
import unittest

from openpyxl import Workbook


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import build_odr_dws_ads_catalog_kb


class OdrDwsAdsCatalogKbTests(unittest.TestCase):
    def make_workbook(self, path: pathlib.Path) -> None:
        wb = Workbook()
        ws = wb.active
        ws.title = "专业-ads表映射"
        ws.append(["专业", "ADS表名", "DWS表名"])
        ws.append(["疼痛专业", "ads_pain_outcome_d", "dws_pain_eval_d"])
        ws.append(["疼痛专业", "ads_pain_outcome_d", "dws_inp_encounter_d"])
        ws.append(["疼痛专业", "ads_pain_quality_d", "dws_pain_eval_d"])
        ws.append(["麻醉专业", "ads_anes_exec_d", "dws_anes_record_d"])

        dep = wb.create_sheet("ads-dws映射")
        dep.append(["ads表", "dws表"])
        dep.append(["ads_pain_outcome_d", "dws_pain_eval_d"])
        dep.append(["ads_pain_outcome_d", "dws_inp_encounter_d"])
        dep.append(["ads_pain_quality_d", "dws_pain_eval_d"])
        dep.append(["ads_pain_quality_d", "dws_dict_dept_d"])
        wb.save(path)

    def test_builds_profession_ads_dws_and_dependency_indexes(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            source = tmp_path / "ODR_DWS_ADS.xlsx"
            out_dir = tmp_path / "kb"
            self.make_workbook(source)

            metadata = build_odr_dws_ads_catalog_kb.build(source, out_dir)

            self.assertEqual(metadata["profession_count"], 2)
            self.assertEqual(metadata["profession_ads_dws_row_count"], 4)
            self.assertEqual(metadata["ads_dws_dependency_row_count"], 4)

            profession_index = json.loads((out_dir / "odr_dws_ads_catalog.profession_index.json").read_text(encoding="utf-8"))
            pain = profession_index["疼痛专业"]
            self.assertEqual(pain["ads_tables"], ["ads_pain_outcome_d", "ads_pain_quality_d"])
            self.assertEqual(
                pain["dws_tables"],
                ["dws_pain_eval_d", "dws_inp_encounter_d", "dws_dict_dept_d"],
            )

            dependency_index = json.loads((out_dir / "odr_dws_ads_catalog.ads_dependency_index.json").read_text(encoding="utf-8"))
            self.assertEqual(
                dependency_index["ads_pain_quality_d"],
                ["dws_pain_eval_d", "dws_dict_dept_d"],
            )

            task_index = json.loads((out_dir / "odr_dws_ads_catalog.task_index.json").read_text(encoding="utf-8"))
            self.assertEqual(task_index["ads_pain_outcome_d"]["task_type"], "ads")
            self.assertEqual(task_index["dws_pain_eval_d"]["task_type"], "dws")


if __name__ == "__main__":
    unittest.main()
