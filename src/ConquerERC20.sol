// SPDX-License-Identifier: MIT
pragma solidity >=0.8.2 <0.9.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title ConquerERC20
 * @author Sebastián Duarte
 * @notice ERC-20 token with max supply cap, using OpenZeppelin's audited implementation
 * @dev Demonstrates mint with supply ceiling and owner-controlled burn
 */
contract ConquerERC20 is ERC20, Ownable {
    // ═══════════════════ ERRORS ═══════════════════
    error ERC20MaxSupplyExceeded();

    // ═══════════════════ EVENTS ═══════════════════
    event MintConquer(address indexed account, uint256 amount);
    event BurnConquer(address indexed account, uint256 amount);

    // ═══════════════════ STATE ═══════════════════
    uint256 private _maxSupply;

    // ═══════════════════ CONSTRUCTOR ═══════════════════
    /// @param maxSupply_ Maximum token supply cap (in smallest unit)
    constructor(uint256 maxSupply_) ERC20("Conquer ERC20", "CT") Ownable(msg.sender) {
        _maxSupply = maxSupply_;
    }

    /// @notice Returns the maximum supply cap
    function maxSupply() public view returns (uint256) {
        return _maxSupply;
    }

    /// @notice Mint tokens to an account (owner only, respects max supply)
    function mint(address account, uint256 value) external onlyOwner {
        if (totalSupply() + value > _maxSupply) {
            revert ERC20MaxSupplyExceeded();
        }
        _mint(account, value);
        emit MintConquer(account, value);
    }

    /// @notice Burn tokens from caller's balance (owner only)
    function burn(uint256 value) external onlyOwner {
        _burn(msg.sender, value);
        emit BurnConquer(msg.sender, value);
    }
}
