// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "../contracts/MAVR.sol";

interface Vm {
    function prank(address) external;
    function expectRevert(bytes4) external;
}

contract MAVRTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    address private constant FOUNDER = address(0xA11CE);
    address private constant TREASURY = address(0xB0B);
    address private constant COMMUNITY_SALES = address(0xC0FFEE);

    MAVR private token;

    function setUp() public {
        token = new MAVR(FOUNDER, TREASURY, COMMUNITY_SALES);
    }

    function testFixedSupplyAndAllocation() public view {
        uint256 unit = 10 ** 18;
        require(token.totalSupply() == 150_000_000 * unit, "wrong total supply");
        require(token.balanceOf(FOUNDER) == 50_000_000 * unit, "wrong founder allocation");
        require(token.balanceOf(TREASURY) == 50_000_000 * unit, "wrong treasury allocation");
        require(token.balanceOf(COMMUNITY_SALES) == 50_000_000 * unit, "wrong community/sales allocation");
        require(token.decimals() == 18, "wrong decimals");
    }

    function testTransfer() public {
        vm.prank(FOUNDER);
        require(token.transfer(TREASURY, 25 ether), "transfer returned false");
        require(token.balanceOf(FOUNDER) == 50_000_000 ether - 25 ether, "sender balance wrong");
        require(token.balanceOf(TREASURY) == 50_000_000 ether + 25 ether, "recipient balance wrong");
    }

    function testApproveAndTransferFrom() public {
        vm.prank(FOUNDER);
        require(token.approve(address(this), 40 ether), "approve returned false");
        require(token.allowance(FOUNDER, address(this)) == 40 ether, "allowance wrong");
        require(token.transferFrom(FOUNDER, TREASURY, 15 ether), "transferFrom returned false");
        require(token.allowance(FOUNDER, address(this)) == 25 ether, "allowance not reduced");
        require(token.balanceOf(TREASURY) == 50_000_000 ether + 15 ether, "transferFrom balance wrong");
    }

    function testRejectsZeroRecipient() public {
        vm.prank(FOUNDER);
        vm.expectRevert(MAVR.ZeroAddress.selector);
        token.transfer(address(0), 1);
    }

    function testRejectsInsufficientBalance() public {
        vm.prank(FOUNDER);
        vm.expectRevert(MAVR.InsufficientBalance.selector);
        token.transfer(TREASURY, 50_000_001 ether);
    }

    function testRejectsInsufficientAllowance() public {
        vm.prank(FOUNDER);
        vm.expectRevert(MAVR.InsufficientAllowance.selector);
        token.transferFrom(FOUNDER, TREASURY, 1);
    }

    function testRejectsZeroWalletInConstructor() public {
        vm.expectRevert(MAVR.ZeroAddress.selector);
        new MAVR(address(0), TREASURY, COMMUNITY_SALES);
    }

    function testRejectsDuplicateAllocationWallets() public {
        vm.expectRevert(MAVR.DuplicateWallet.selector);
        new MAVR(FOUNDER, FOUNDER, COMMUNITY_SALES);
    }
}
