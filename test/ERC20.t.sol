// SPDX-License-Identifier: MIT
pragma solidity >=0.8.2 <0.9.0;

import "forge-std/Test.sol";
import "../src/base/ERC20.sol";

/// @dev Concrete contract to test the abstract-like ERC20 base
contract TestToken is ERC20 {
    constructor() ERC20("Test Token", "TST") {}

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }

    function burn(address from, uint256 amount) external {
        _burn(from, amount);
    }
}

contract ERC20Test is Test {
    TestToken token;
    address alice = address(0x1);
    address bob = address(0x2);
    address charlie = address(0x3);

    function setUp() public {
        token = new TestToken();
        token.mint(alice, 1000 ether);
    }

    // ═══════════════════ METADATA ═══════════════════

    function test_Name() public view {
        assertEq(token.name(), "Test Token");
    }

    function test_Symbol() public view {
        assertEq(token.symbol(), "TST");
    }

    function test_Decimals() public view {
        assertEq(token.decimals(), 18);
    }

    // ═══════════════════ MINT ═══════════════════

    function test_MintIncreasesSupply() public {
        uint256 supplyBefore = token.totalSupply();
        token.mint(bob, 500 ether);
        assertEq(token.totalSupply(), supplyBefore + 500 ether);
    }

    function test_MintIncreasesBalance() public {
        token.mint(bob, 500 ether);
        assertEq(token.balanceOf(bob), 500 ether);
    }

    function test_RevertIf_MintToZeroAddress() public {
        vm.expectRevert("ERC20: mint to the zero address");
        token.mint(address(0), 100 ether);
    }

    // ═══════════════════ TRANSFER ═══════════════════

    function test_Transfer() public {
        vm.prank(alice);
        bool success = token.transfer(bob, 200 ether);
        assertTrue(success);
        assertEq(token.balanceOf(alice), 800 ether);
        assertEq(token.balanceOf(bob), 200 ether);
    }

    function test_RevertIf_TransferExceedsBalance() public {
        vm.prank(alice);
        vm.expectRevert("ERC20: transfer amount exceeds balance");
        token.transfer(bob, 2000 ether);
    }

    function test_RevertIf_TransferToZeroAddress() public {
        vm.prank(alice);
        vm.expectRevert("ERC20: transfer to the zero address");
        token.transfer(address(0), 100 ether);
    }

    // ═══════════════════ APPROVE & ALLOWANCE ═══════════════════

    function test_Approve() public {
        vm.prank(alice);
        bool success = token.approve(bob, 500 ether);
        assertTrue(success);
        assertEq(token.allowance(alice, bob), 500 ether);
    }

    function test_TransferFrom() public {
        vm.prank(alice);
        token.approve(bob, 300 ether);

        vm.prank(bob);
        token.transferFrom(alice, charlie, 200 ether);

        assertEq(token.balanceOf(alice), 800 ether);
        assertEq(token.balanceOf(charlie), 200 ether);
        assertEq(token.allowance(alice, bob), 100 ether);
    }

    function test_RevertIf_TransferFromExceedsAllowance() public {
        vm.prank(alice);
        token.approve(bob, 100 ether);

        vm.prank(bob);
        vm.expectRevert("ERC20: insufficient allowance");
        token.transferFrom(alice, charlie, 200 ether);
    }

    function test_IncreaseAllowance() public {
        vm.prank(alice);
        token.approve(bob, 100 ether);

        vm.prank(alice);
        token.increaseAllowance(bob, 50 ether);

        assertEq(token.allowance(alice, bob), 150 ether);
    }

    function test_DecreaseAllowance() public {
        vm.prank(alice);
        token.approve(bob, 100 ether);

        vm.prank(alice);
        token.decreaseAllowance(bob, 30 ether);

        assertEq(token.allowance(alice, bob), 70 ether);
    }

    function test_RevertIf_DecreaseAllowanceBelowZero() public {
        vm.prank(alice);
        token.approve(bob, 50 ether);

        vm.prank(alice);
        vm.expectRevert("ERC20: decreased allowance below zero");
        token.decreaseAllowance(bob, 100 ether);
    }

    function test_UnlimitedAllowanceNotDecreased() public {
        vm.prank(alice);
        token.approve(bob, type(uint256).max);

        vm.prank(bob);
        token.transferFrom(alice, charlie, 100 ether);

        // Max allowance should remain unchanged
        assertEq(token.allowance(alice, bob), type(uint256).max);
    }

    // ═══════════════════ BURN ═══════════════════

    function test_Burn() public {
        uint256 supplyBefore = token.totalSupply();
        token.burn(alice, 300 ether);
        assertEq(token.balanceOf(alice), 700 ether);
        assertEq(token.totalSupply(), supplyBefore - 300 ether);
    }

    function test_RevertIf_BurnExceedsBalance() public {
        vm.expectRevert("ERC20: burn amount exceeds balance");
        token.burn(alice, 2000 ether);
    }
}
