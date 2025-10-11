-include .env

all : install fbuild

install :; forge soldeer install

update :; forge soldeer update

format :; forge fmt

compile :; forge compile

fbuild :; forge build

ftest :; forge test

snapshot :; forge snapshot

anvil :; anvil -m 'test test test test test test test test test test test junk' --steps-tracing --block-time 1

precommit :; forge fmt && git add .

simulate-staking-contract-deployment :; forge script script/DeployStaking.s.sol \
	--rpc-url $(RPC_URL) \
	--private-key $(PRIVATE_KEY) \
	-vvvv

deploy-staking-contract :; forge script script/DeployStaking.s.sol \
	--rpc-url $(RPC_URL) \
	--private-key $(PRIVATE_KEY) \
	--verify \
	--verifier-url $(VERIFIER_URL) \
	--etherscan-api-key $(ETHERSCAN_API_KEY) \
	--broadcast \
	--retries 20 \
	-vvvv

simulate-staking-rewards-manager-deployment :; forge script script/DeployStakingRewardsManager.s.sol \
	--rpc-url $(RPC_URL) \
	--private-key $(PRIVATE_KEY) \
	-vvvv

deploy-staking-rewards-manager :; forge script script/DeployStakingRewardsManager.s.sol \
	--rpc-url $(RPC_URL) \
	--private-key $(PRIVATE_KEY) \
	--verify \
	--verifier-url $(VERIFIER_URL) \
	--etherscan-api-key $(ETHERSCAN_API_KEY) \
	--broadcast \
	--retries 20 \
	-vvvv