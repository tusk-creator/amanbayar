"""Log hasil forge test + smoke test AmanBayar putaran 3 ke mlflow (repo bank venv-ml).

Jalankan: ~/workspace/emmi/dorahacks/repos-baru/venv-ml/bin/python web-test/log_mlflow.py
Store lokal SQLite di web-test/mlflow.db — tidak ada server, tidak ada kunci.
"""
import mlflow

mlflow.set_tracking_uri("sqlite:///web-test/mlflow.db")
mlflow.set_experiment("amanbayar-review-r3")
with mlflow.start_run(run_name="putaran-3-39-tes"):
    mlflow.log_param("forge", "1.10.1")
    mlflow.log_param("solc", "0.8.39")
    mlflow.log_param("evm", "shanghai")
    mlflow.log_param("token", "tUSD8-real-fork")
    mlflow.log_metric("tests_unit_passed", 37)
    mlflow.log_metric("tests_fork_passed", 2)
    mlflow.log_metric("tests_total_passed", 39)
    mlflow.log_metric("tests_failed", 0)
    mlflow.log_metric("smoke_checks_passed", 23)
    mlflow.log_metric("smoke_checks_total", 23)
    mlflow.log_metric("fork_fullflow_gas", 650310)
    mlflow.log_metric("fork_dispute_gas", 511539)
    print("MLFLOW-OK run_id:", mlflow.active_run().info.run_id)
