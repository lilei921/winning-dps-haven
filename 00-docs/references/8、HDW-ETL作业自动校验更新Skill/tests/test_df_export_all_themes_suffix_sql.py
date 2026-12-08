import pathlib
import sys
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_export_all_themes_suffix_sql


class ExportAllThemesSuffixSqlTests(unittest.TestCase):
    def test_theme_catalog_maps_groups(self):
        themes, mapping = df_export_all_themes_suffix_sql.theme_catalog(
            [
                {
                    "id": "theme-1",
                    "themeName": "专科质控",
                    "dfDiJobGroupList": [{"id": "group-1", "jobGroupName": "整形"}],
                }
            ]
        )

        self.assertEqual(themes, [{"themeId": "theme-1", "themeName": "专科质控"}])
        self.assertEqual(mapping, {"group-1": "专科质控"})

    def test_theme_catalog_deduplicates_repeated_display_names(self):
        themes, mapping = df_export_all_themes_suffix_sql.theme_catalog(
            [
                {"id": "theme-1", "themeName": "ODS", "dfDiJobGroupList": [{"id": "group-1"}]},
                {"id": "theme-2", "themeName": "ODS", "dfDiJobGroupList": [{"id": "group-2"}]},
            ]
        )

        self.assertEqual(themes, [{"themeId": "theme-1", "themeName": "ODS"}])
        self.assertEqual(mapping, {"group-1": "ODS", "group-2": "ODS"})

    def test_duplicate_names_only_conflict_for_different_ids_in_same_theme(self):
        rows = [
            {"themeName": "A", "transformName": "ONE_60", "transformId": "1", "parentJobName": "P1"},
            {"themeName": "A", "transformName": "ONE_60", "transformId": "2", "parentJobName": "P2"},
            {"themeName": "B", "transformName": "ONE_60", "transformId": "3", "parentJobName": "P3"},
        ]

        conflicts = df_export_all_themes_suffix_sql.duplicate_output_names(rows)

        self.assertEqual(len(conflicts), 1)
        self.assertEqual(conflicts[0]["themeName"], "A")
        self.assertEqual(conflicts[0]["transformIds"], ["1", "2"])

    def test_parent_subdirectory_layout_resolves_names_from_different_parents(self):
        rows = [
            {"themeName": "A", "transformName": "ONE_60", "transformId": "1", "parentJobName": "P1"},
            {"themeName": "A", "transformName": "ONE_60", "transformId": "2", "parentJobName": "P2"},
        ]

        self.assertEqual(
            df_export_all_themes_suffix_sql.duplicate_output_names(rows, include_parent=True),
            [],
        )

    def test_parent_theme_falls_back_to_group_tree(self):
        parent = {"jobGroupId": "group-1"}

        self.assertEqual(
            df_export_all_themes_suffix_sql.parent_theme_name(parent, {"group-1": "专科质控"}),
            "专科质控",
        )


if __name__ == "__main__":
    unittest.main()
