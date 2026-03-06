// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import "./TokenVault.sol";
import "./TokenNFT.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract VaultFactory {

    VaultNFT public vaultnft;

    /// @notice vault address for each ERC20 token
    mapping(address => address) public tokenvault;
    /// @notice tokenId representing a vault NFT for each vault address
    mapping(address => uint256) public vaultToTokenId;

    constructor() {
        vaultnft = new VaultNFT();
    }

    /// @notice create or get existing vault for a token and deposit amount
    /// @param token ERC20 token contract address
    /// @param user address on whose behalf the deposit is made
    /// @param amount number of tokens to deposit (in smallest units)
    function createVault(address token, address user, uint256 amount) external {
        require(amount > 0, "NO_AMOUNT");

        address vault = tokenvault[token];

        if (vault == address(0)) {
            vault = _deployVault(token);
            tokenvault[token] = vault;
            // mint NFT to the provided user and remember id
            vaultToTokenId[vault] = vaultnft.mint(user, vault, token, amount);
        }

        IERC20(token).transferFrom(msg.sender, vault, amount);
        TokenVault(vault).deposit(amount, msg.sender);

        // update nft metadata with new total
        _updateNFT(vault);
    }

    /// @notice deposit further tokens into an existing vault
    function depositToVault(address token, uint256 amount) external {
        require(amount > 0, "NO_AMOUNT");
        address vault = tokenvault[token];
        require(vault != address(0), "NO_VAULT");

        IERC20(token).transferFrom(msg.sender, vault, amount);
        TokenVault(vault).deposit(amount, msg.sender);
        _updateNFT(vault);
    }

    function _updateNFT(address vault) internal {
        uint256 id = vaultToTokenId[vault];
        uint256 total = TokenVault(vault).totaldeposits();
        vaultnft.updateAmount(id, total);
    }

    function _deployVault(address token) internal returns(address vault) {
        bytes32 salt = bytes32(uint256(uint160(token)));
        vault = address(
            new TokenVault{salt: salt}(IERC20(token))
        );
    }
}
