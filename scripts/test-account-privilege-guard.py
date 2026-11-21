"""Check account permissions in an isolated, temporary PostgreSQL container."""
import os
import pathlib
import subprocess
import time

root = pathlib.Path(__file__).resolve().parents[1]
name = f"daily-libra-security-{os.getpid()}"
subprocess.run([
    "docker", "run", "-d", "--rm", "--name", name, "--user", "postgres",
    "--network", "none", "--cpus=1", "--memory=512m", "--pids-limit=128",
    "--cap-drop=ALL", "--security-opt=no-new-privileges",
    "-e", "POSTGRES_HOST_AUTH_METHOD=trust", "postgres:16-alpine",
], capture_output=True, check=True)
try:
    for _ in range(30):
        if subprocess.run(["docker", "exec", name, "pg_isready", "-U", "postgres"], capture_output=True).returncode == 0:
            break
        time.sleep(1)
    else:
        raise RuntimeError("Disposable PostgreSQL did not become ready")
    sql = "\n".join(p.read_text() for p in [
        root / "tests/security/account-guard-fixture.sql",
        root / "supabase/migrations/020_account_privilege_guard.sql",
        root / "tests/security/account-guard-assertions.sql",
    ])
    subprocess.run(["docker", "exec", "-i", name, "psql", "-U", "postgres", "-v", "ON_ERROR_STOP=1"], input=sql, text=True, check=True)
finally:
    subprocess.run(["docker", "rm", "-f", name], capture_output=True, check=True)
