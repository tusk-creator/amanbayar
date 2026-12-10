"""Log hasil forge test + smoke test AmanBayar putaran 8 ke mlflow (repo bank venv-ml).

Jalankan: ~/workspace/emmi/dorahacks/repos-baru/venv-ml/bin/python web-test/log_mlflow_r8.py
Store lokal SQLite di web-test/mlflow.db — tidak ada server, tidak ada kunci.
Putaran 8 = web saja (view Profil Freelancer), kontrak tidak berubah:
forge 85/85 + gas fork identik putaran 7; smoke naik 33 -> 38 (5 cek baru).
"""
import mlflow

mlflow.set_tracking_uri("sqlite:///web-test/mlflow.db")
mlflow.set_experiment("amanbayar-review-r8")
with mlflow.start_run(run_name="putaran-8-85-tes-38-smoke"):
    mlflow.log_param("forge", "1.10.1")
    mlflow.log_param("solc", "0.8.39")
    mlflow.log_param("evm", "shanghai")
    mlflow.log_param("token", "tUSD8-real-fork")
    mlflow.log_param("contract_changed", "no")
    mlflow.log_metric("tests_unit_passed", 72)
    mlflow.log_metric("tests_hostile_passed", 10)
    mlflow.log_metric("tests_fork_passed", 2)
    mlflow.log_metric("tests_total_passed", 85)
    mlflow.log_metric("tests_failed", 0)
    mlflow.log_metric("smoke_checks_passed", 38)
    mlflow.log_metric("smoke_checks_total", 38)
    mlflow.log_metric("fork_fullflow_gas", 760629)
    mlflow.log_metric("fork_dispute_gas", 579315)
    mlflow.log_metric("slither_info", 17)
    mlflow.log_metric("slither_high_medium", 0)
    print("MLFLOW-OK run_id:", mlflow.active_run().info.run_id)
