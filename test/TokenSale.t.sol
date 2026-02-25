// SPDX-License-Identifier: MIT
pragma solidity >=0.8.2 <0.9.0;

import "forge-std/Test.sol";
import "../src/TokenSale.sol";
import "../src/base/ERC20.sol";

/// @dev Simple mintable token for testing
contract MockToken is ERC20 {
    constructor() ERC20("Mock Token", "MCK") {}

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract TokenSaleTest is Test {
    TokenSale sale;
    MockToken token;

    address buyer = address(0x1);
    address saleOwner = address(this);

    function setUp() public {
        token = new MockToken();
        sale = new TokenSale(address(token));

        // Fund the sale contract with tokens
        token.mint(address(sale), 1000 ether);

        // Fund the buyer with ETH
        vm.deal(buyer, 100 ether);
    }

    function test_Purchase() public {
        vm.prank(buyer);
        sale.purchase{value: 2 ether}();
        assertEq(token.balanceOf(buyer), 2 ether);
    }

    function test_RevertIf_InsufficientPayment() public {
        vm.prank(buyer);
        vm.expectRevert(TokenSale.InvalidAmount.selector);
        sale.purchase{value: 0.5 ether}();
    }

    function test_ContractAccumulatesETH() public {
        vm.prank(buyer);
        sale.purchase{value: 3 ether}();
        assertEq(sale.getBalance(), 3 ether);
    }

    function test_Withdraw() public {
        vm.prank(buyer);
        sale.purchase{value: 5 ether}();

        uint256 ownerBalBefore = saleOwner.balance;
        sale.withdraw();
        assertEq(saleOwner.balance, ownerBalBefore + 5 ether);
        assertEq(sale.getBalance(), 0);
    }

    function test_RevertIf_NonOwnerWithdraws() public {
        vm.prank(buyer);
        sale.purchase{value: 5 ether}();

        vm.prank(buyer);
        vm.expectRevert("Not the owner");
        sale.withdraw();
    }

    receive() external payable {}
}
