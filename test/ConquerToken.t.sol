// SPDX-License-Identifier: MIT
pragma solidity >=0.8.2 <0.9.0;

import "forge-std/Test.sol";
import "../src/ConquerToken.sol";

contract ConquerTokenTest is Test {
    ConquerToken token;
    address deployer = address(this);
    address alice = address(0x1);
    address bob = address(0x2);

    function setUp() public {
        token = new ConquerToken();
    }

    function test_NameAndSymbol() public view {
        assertEq(token.name(), "CONQUER");
        assertEq(token.symbol(), "CNQ");
    }

    function test_DeployerHasMinterRole() public view {
        assertTrue(token.hasRole(token.MINTER_ROLE(), deployer));
    }

    function test_DeployerHasBurnerRole() public view {
        assertTrue(token.hasRole(token.BURNER_ROLE(), deployer));
    }

    function test_MintTokens() public {
        token.mintTokens(100);
        assertEq(token.balanceOf(deployer), 100 ether);
    }

    function test_BurnTokens() public {
        token.mintTokens(100);
        token.burnTokens(50);
        assertEq(token.balanceOf(deployer), 50 ether);
    }

    function test_RevertIf_NonMinterMints() public {
        vm.prank(alice);
        vm.expectRevert();
        token.mintTokens(100);
    }

    function test_RevertIf_NonBurnerBurns() public {
        vm.prank(alice);
        vm.expectRevert();
        token.burnTokens(100);
    }
}
