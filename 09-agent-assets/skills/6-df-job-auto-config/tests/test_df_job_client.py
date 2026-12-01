import json
import pathlib
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_job_client


class DataFactoryClientTests(unittest.TestCase):
    def test_build_headers_matches_frontend_authorization_shape(self):
        headers = df_job_client.build_headers(
            token="abc123",
            tokey="datafactory",
            ticket="ticket-1",
            accept_system_org="1",
        )

        self.assertEqual(headers["Authorization"], "datafactory@abc123")
        self.assertEqual(headers["X-LOCALE"], "zh_CN")
        self.assertEqual(headers["ticket"], "ticket-1")
        self.assertEqual(headers["Accept-system-org"], "1")

    def test_build_headers_normalizes_browser_locale_shape(self):
        headers = df_job_client.build_headers(token="abc123", locale="zh-CN")

        self.assertEqual(headers["X-LOCALE"], "zh_CN")

    def test_build_job_payload_uses_designer_json_detail_contract(self):
        payload = df_job_client.build_job_payload(
            job_name="codex-test",
            job_group_id="493723258228537345",
            steps=[{"id": "start_1", "data": {"type": "Start", "name": "开始"}}],
            hops=[],
        )

        self.assertEqual(payload["jobName"], "codex-test")
        self.assertEqual(payload["jobType"], "job")
        self.assertEqual(payload["jobGroupId"], "493723258228537345")
        self.assertEqual(payload["isDel"], 0)
        self.assertEqual(payload["isEnable"], 0)
        self.assertEqual(json.loads(payload["jsonDetail"])["ver"], "2.02")
        self.assertEqual(payload["jobExtra"], "{}")

    def test_build_flow_payload_uses_dispatch_workflow_contract(self):
        payload = df_job_client.build_flow_payload(
            flow_name="codex-flow",
            workflow_group_id="493723258228537345",
            steps=[],
            hops=[],
        )

        self.assertEqual(payload["flowName"], "codex-flow")
        self.assertEqual(payload["workflowGroup"], {"id": "493723258228537345"})
        self.assertEqual(json.loads(payload["flowContent"])["ver"], "2.02")

    def test_build_job_list_payload_matches_processdesign_defaults(self):
        payload = df_job_client.build_job_list_payload(page_num=1, page_size=15)

        self.assertEqual(
            payload,
            {
                "pageNum": 1,
                "pageSize": 15,
                "queryParams": {
                    "F_isDel_eq": 0,
                    "F_jobType_eq": "job",
                    "F_parentId_isEmpty": None,
                    "F_jobName_like": "",
                    "ORDER_createTime_desc": "0",
                },
            },
        )

    def test_endpoint_selection_uses_frontend_save_apis(self):
        self.assertEqual(
            df_job_client.endpoint_for("job"),
            "/dataIntegration/api/v1/dfDiJob/save",
        )
        self.assertEqual(
            df_job_client.endpoint_for("flow"),
            "/dispatchCenterService/api/v1/dfScWorkflow/save",
        )

    def test_frontend_password_encryption_matches_datafactory_bundle(self):
        self.assertEqual(
            df_job_client.frontend_encrypt_password("secret"),
            "K+8JWKSsdcR8j0rdfjGZ9g==",
        )

    def test_build_login_payload_encrypts_password(self):
        payload = df_job_client.build_login_payload(
            user_id="winningAdmin",
            password="secret",
            org_id="1",
        )

        self.assertEqual(payload["userId"], "winningAdmin")
        self.assertEqual(payload["orgId"], "1")
        self.assertEqual(payload["password"], "K+8JWKSsdcR8j0rdfjGZ9g==")

    def test_extract_login_auth_env_uses_frontend_storage_fields(self):
        env = df_job_client.extract_login_auth_env(
            {
                "code": 200,
                "data": {
                    "portal_accessToken": "token-1",
                    "portal_jti": "ticket-1",
                },
            },
            org_id="1",
        )

        self.assertEqual(env["DF_TOKEN"], "token-1")
        self.assertEqual(env["DF_TOKEY"], "datafactory")
        self.assertEqual(env["DF_TICKET"], "ticket-1")
        self.assertEqual(env["DF_ACCEPT_SYSTEM_ORG"], "1")
        self.assertEqual(env["DF_LOCALE"], "zh_CN")

    def test_build_hospital_info_payload_uses_frontend_user_id_field(self):
        self.assertEqual(
            df_job_client.build_hospital_info_payload("winningAdmin"),
            {"userId": "winningAdmin"},
        )

    def test_load_login_config_reads_login_inputs(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            config_path = pathlib.Path(tmpdir) / "df_login_config.json"
            config_path.write_text(
                json.dumps(
                    {
                        "base_url": "http://df.example:8888",
                        "user_id": "winningAdmin",
                        "password": "secret",
                        "org_id": "1",
                        "locale": "zh_CN",
                        "tokey": "datafactory",
                    }
                ),
                encoding="utf-8",
            )

            config = df_job_client.load_login_config(str(config_path), required=True)

        self.assertEqual(config["base_url"], "http://df.example:8888")
        self.assertEqual(config["user_id"], "winningAdmin")
        self.assertEqual(config["password"], "secret")
        self.assertEqual(config["org_id"], "1")

    def test_resolve_config_value_prefers_cli_value_over_config(self):
        config = {"user_id": "from-config", "username": "legacy-config"}

        self.assertEqual(
            df_job_client.resolve_config_value(
                config,
                "user_id",
                cli_value="from-cli",
                aliases=["username"],
                required=True,
            ),
            "from-cli",
        )

    def test_resolve_config_value_accepts_aliases(self):
        config = {"username": "legacy-config"}

        self.assertEqual(
            df_job_client.resolve_config_value(config, "user_id", aliases=["username"]),
            "legacy-config",
        )

    def test_resolve_login_settings_reads_config_and_keeps_cli_override(self):
        args = type(
            "Args",
            (),
            {
                "base_url": None,
                "user_id": "from-cli",
                "org_id": None,
                "password_env": None,
                "encrypted_password": None,
                "tokey": None,
                "locale": None,
                "format": "shell",
            },
        )()
        config = {
            "base_url": "http://df.example:8888",
            "user_id": "from-config",
            "password": "secret",
            "org_id": "1",
            "tokey": "datafactory",
            "locale": "zh-CN",
        }

        settings = df_job_client.resolve_login_settings(args, config)

        self.assertEqual(settings["base_url"], "http://df.example:8888")
        self.assertEqual(settings["user_id"], "from-cli")
        self.assertEqual(settings["password"], "secret")
        self.assertEqual(settings["org_id"], "1")
        self.assertEqual(settings["locale"], "zh_CN")


if __name__ == "__main__":
    unittest.main()
