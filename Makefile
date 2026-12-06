
-include .env

CONTRACT := src/TokenizedVault.sol:TokenizedVault
ACCOUNT := hassanAccount

deploy:
	forge create $(CONTRACT) \
		--account $(ACCOUNT) \
		--rpc-url $(RPC_URL) \
		--broadcast \
		--constructor-args $(TOKEN_ADDRESS)

verify-etherscan:
	@forge verify-contract $(CONTRACT_ADDRESS) $(CONTRACT) \
		--chain sepolia \
		--etherscan-api-key $(ETHERSCAN_API_KEY) \
		--constructor-args "$$(cast abi-encode 'constructor(address)' $(TOKEN_ADDRESS))" \
		--watch

verify-blockscout:
	@forge verify-contract $(CONTRACT_ADDRESS) $(CONTRACT) \
		--chain sepolia \
		--verifier blockscout \
		--verifier-url https://eth-sepolia.blockscout.com/api/ \
		--constructor-args "$$(cast abi-encode 'constructor(address)' $(TOKEN_ADDRESS))"

verify-sourcify:
	@forge verify-contract $(CONTRACT_ADDRESS) $(CONTRACT) \
		--chain sepolia \
		--verifier sourcify \
		--constructor-args "$$(cast abi-encode 'constructor(address)' $(TOKEN_ADDRESS))"

verify-all:
	-@$(MAKE) verify-etherscan
	-@$(MAKE) verify-blockscout
	-@$(MAKE) verify-sourcify

check-token:
	@cast call $(TOKEN_ADDRESS) "name()(string)" --rpc-url $(RPC_URL)
	@cast call $(TOKEN_ADDRESS) "symbol()(string)" --rpc-url $(RPC_URL)
	@cast call $(TOKEN_ADDRESS) "decimals()(uint8)" --rpc-url $(RPC_URL)

check-vault-token:
	@cast call $(CONTRACT_ADDRESS) "token()(address)" --rpc-url $(RPC_URL)

check-vault-supply:
	@cast call $(CONTRACT_ADDRESS) "totalSupply()(uint256)" --rpc-url $(RPC_URL)

.PHONY: deploy verify-etherscan verify-blockscout verify-sourcify \
        verify-all check-token check-vault-token check-vault-supply
