// SPDX-License-Identifier: MIT
pragma solidity >=0.8.2 <0.9.0;

/**
 * @title TokenSale
 * @author Sebastián Duarte
 * @notice Simple token sale contract — users send ETH to purchase ERC-20 tokens at a fixed price
 * @dev References an external ERC-20 token contract for transfers
 */
interface IERC20Sale {
    function transfer(address to, uint256 amount) external;
    function decimals() external view returns (uint256);
}

contract TokenSale {
    // ═══════════════════ ERRORS ═══════════════════
    error InvalidAmount();
    error WithdrawFailed();

    // ═══════════════════ STATE ═══════════════════
    uint256 public tokenPrice = 1 ether;
    IERC20Sale public token;
    address public owner;

    // ═══════════════════ EVENTS ═══════════════════
    event Purchase(address indexed buyer, uint256 amount);
    event Withdraw(address indexed owner, uint256 amount);

    // ═══════════════════ CONSTRUCTOR ═══════════════════
    constructor(address _token) {
        token = IERC20Sale(_token);
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not the owner");
        _;
    }

    /// @notice Purchase tokens by sending ETH
    function purchase() public payable {
        if (msg.value < tokenPrice) {
            revert InvalidAmount();
        }
        uint256 tokensToTransfer = msg.value / tokenPrice;
        token.transfer(msg.sender, tokensToTransfer * 10 ** token.decimals());

        emit Purchase(msg.sender, tokensToTransfer);
    }

    /// @notice Withdraw accumulated ETH from sales (owner only)
    function withdraw() external onlyOwner {
        uint256 balance = address(this).balance;
        (bool success, ) = owner.call{value: balance}("");
        if (!success) {
            revert WithdrawFailed();
        }
        emit Withdraw(owner, balance);
    }

    /// @notice Check contract ETH balance
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
