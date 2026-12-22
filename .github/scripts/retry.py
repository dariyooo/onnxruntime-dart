"""Runs a command that downloads something, again if it fails."""

from __future__ import annotations

import subprocess
import time

# Seconds before each further attempt. Long enough for a rate limit or a
# gateway error to clear.
DELAYS = (30, 90)


def run(command, *, sleep=time.sleep, **kwargs) -> None:
    """Runs [command], and raises if the last attempt fails as well.

    Only for steps that download. Retrying a compile would hide a real failure
    behind three times the wait.
    """
    for delay in (*DELAYS, None):
        result = subprocess.run(command, check=False, **kwargs)
        if result.returncode == 0:
            return
        if delay is None:
            raise subprocess.CalledProcessError(result.returncode, command)
        print(f"::warning::exit {result.returncode}, trying again in {delay}s",
              flush=True)
        sleep(delay)
