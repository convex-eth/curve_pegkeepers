PYTHON ?= python3.11
VENV := .venv
RELEASE_CANARY_BLOCK ?= 25868730
V3_RELEASE_EVIDENCE_COMMIT := c3a07b66517d91430c0b739f86e4b7c921d9510f

.PHONY: setup build test check check-release-evidence release-canary clean

setup:
	$(PYTHON) -m venv $(VENV)
	$(VENV)/bin/python -m pip install -v -r requirements.txt
	git submodule update --init --recursive

build:
	forge build

test:
	forge test --force -vvv

check:
	forge fmt --check
	git diff --check
	forge lint
	python3 scripts/check-no-vyper-defaults.py
	forge build --force
	forge build --sizes
	python3 scripts/check-vyper-solidity-abi.py \
		out/PegKeeperV3.vy/PegKeeperV3.json \
		out/IPegKeeperV3.sol/IPegKeeperV3.json
	python3 scripts/check-vyper-solidity-abi.py \
		out/PegKeeperPolicy.vy/PegKeeperPolicy.json \
		out/IPegKeeperPolicy.sol/IPegKeeperPolicy.json
	python3 scripts/check-vyper-solidity-abi.py \
		out/PegKeeperRegistry.vy/PegKeeperRegistry.json \
		out/IPegKeeperRegistry.sol/IPegKeeperRegistry.json
	python3 scripts/check-vyper-solidity-abi.py \
		out/ChainlinkStablecoinOracle.vy/ChainlinkStablecoinOracle.json \
		out/IChainlinkStablecoinOracle.sol/IChainlinkStablecoinOracle.json
	$(MAKE) check-release-evidence
	$(MAKE) test

check-release-evidence:
	git diff --exit-code $(V3_RELEASE_EVIDENCE_COMMIT) -- \
		deployments/mainnet/PegKeeperV3-release.json \
		docs/pegkeeper-v3-release-checklist.md \
		scripts/verify-release-manifest.py

release-canary:
	@test -n "$$ETH_RPC_URL" || (printf '%s\n' 'ETH_RPC_URL is required' >&2; exit 1)
	@forge build --force
	@forge script script/PegKeeperV3ReleaseCanary.s.sol:PegKeeperV3ReleaseCanary \
		--rpc-url "$$ETH_RPC_URL" \
		--fork-block-number "$(RELEASE_CANARY_BLOCK)" \
		--skip .vy \
		-vv

clean:
	forge clean
