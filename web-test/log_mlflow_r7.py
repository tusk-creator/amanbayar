"""Log hasil forge test + smoke test AmanBayar putaran 7 ke mlflow (repo bank venv-ml).

Jalankan: ~/workspace/emmi/dorahacks/repos-baru/venv-ml/bin/python web-test/log_mlflow_r7.py
Store lokal SQLite di web-test/mlflow.db — tidak ada server, tidak ada kunci.
"""
import mlflow

mlflow.set_tracking_uri("sqlite:///web-test/mlflow.db")
mlflow.set_experiment("amanbayar-review-r7")
with mlflow.start_run(run_name="putaran-7-85-tes"):
    mlflow.log_param("forge", "1.10.1")
    mlflow.log_param("solc", "0.8.39")
    mlflow.log_param("evm", "shanghai")
    mlflow.log_param("token", "tUSD8-real-fork")
    mlflow.log_metric("tests_unit_passed", 72)
    mlflow.log_metric("tests_hostile_passed", 10)
    mlflow.log_metric("tests_fork_passed", 2)
    mlflow.log_metric("tests_total_passed", 85)
    mlflow.log_metric("tests_failed", 0)
    mlflow.log_metric("smoke_checks_passed", 33)
    mlflow.log_metric("smoke_checks_total", 33)
    mlflow.log_metric("fork_fullflow_gas", 760629)
    mlflow.log_metric("fork_dispute_gas", 579315)
    mlflow.log_metric("slither_info", 17)
    mlflow.log_metric("slither_high_medium", 0)
    print("MLFLOW-OK run_id:", mlflow.active_run().info.run_id)
