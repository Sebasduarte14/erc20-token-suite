// SPDX-License-Identifier: MIT
pragma solidity >=0.8.2 <0.9.0;

import {ERC20} from "./base/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ConquerToken
 * @author Sebastián Duarte
 * @notice ERC-20 token with role-based minting and burning using OpenZeppelin AccessControl
 * @dev Extends custom ERC20 implementation with MINTER_ROLE and BURNER_ROLE
 */
contract ConquerToken is ERC20, Ownable, AccessControl {
    // ═══════════════════ ERRORS ═══════════════════
    error NotAllowed();

    // ═══════════════════ ROLES ═══════════════════
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

    // ═══════════════════ CONSTRUCTOR ═══════════════════
    constructor() ERC20("CONQUER", "CNQ") Ownable(msg.sender) {
        _grantRole(MINTER_ROLE, msg.sender);
        _grantRole(BURNER_ROLE, msg.sender);
    }

    /// @notice Mint tokens to the caller (MINTER_ROLE required)
    /// @param amount Number of tokens to mint (in whole units, decimals applied internally)
    function mintTokens(uint256 amount) external onlyRole(MINTER_ROLE) {
        _mint(msg.sender, amount * 10 ** decimals());
    }

    /// @notice Burn tokens from the caller (BURNER_ROLE required)
    /// @param amount Number of tokens to burn (in whole units, decimals applied internally)
    function burnTokens(uint256 amount) external onlyRole(BURNER_ROLE) {
        _burn(msg.sender, amount * 10 ** decimals());
    }
}
