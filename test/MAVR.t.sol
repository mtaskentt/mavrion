// SPDX-License-Identifier: MIT
pragma solidity ^0.8.31;

import "../contracts/MAVR.sol";

interface Vm {
    function prank(address) external;
    function expectRevert(bytes4) external;
}

contract MAVRTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    address private constant FOUNDER = address(0xA11CE);
    address private constant OTHER = address(0xB0B);

    MAVR private token;

    function setUp() public {
        token = new MAVR(FOUNDER);
    }

    function testFixedSupplyAssignedToFounder() public view {
        uint256 expectedSupply = 150_000_000 * 10 ** 18;
        require(token.totalSupply() == expectedSupply, "wrong total supply");
        require(token.balanceOf(FOUNDER) == expectedSupply, "founder must receive full supply");
        require(token.balanceOf(OTHER) == 0, "other wallet must start empty");
        require(token.decimals() == 18, "wrong decimals");
    }

    function testTransfer() public {
        vm.prank(FOUNDER);
        require(token.transfer(OTHER, 25 ether), "transfer returned false");
        require(token.balanceOf(FOUNDER) == 150_000_000 ether - 25 ether, "sender balance wrong");
        require(token.balanceOf(OTHER) == 25 ether, "recipient balance wrong");
    }

    function testApproveAndTransferFrom() public {
        vm.prank(FOUNDER);
        require(token.approve(address(this), 40 ether), "approve returned false");
        require(token.allowance(FOUNDER, address(this)) == 40 ether, "allowance wrong");
        require(token.transferFrom(FOUNDER, OTHER, 15 ether), "transferFrom returned false");
        require(token.allowance(FOUNDER, address(this)) == 25 ether, "allowance not reduced");
        require(token.balanceOf(OTHER) == 15 ether, "transferFrom balance wrong");
    }

    function testRejectsZeroRecipient() public {
        vm.prank(FOUNDER);
        vm.expectRevert(MAVR.ZeroAddress.selector);
        token.transfer(address(0), 1);
    }

    function testRejectsInsufficientBalance() public {
        vm.prank(FOUNDER);
        vm.expectRevert(MAVR.InsufficientBalance.selector);
        token.transfer(OTHER, 150_000_001 ether);
    }

    function testRejectsInsufficientAllowance() public {
        vm.prank(FOUNDER);
        vm.expectRevert(MAVR.InsufficientAllowance.selector);
        token.transferFrom(FOUNDER, OTHER, 1);
    }

    function testRejectsZeroWalletInConstructor() public {
        vm.expectRevert(MAVR.ZeroAddress.selector);
        new MAVR(address(0));
    }

    function testSupplyRemainsConstantAfterTransfers() public {
        uint256 supplyBefore = token.totalSupply();
        vm.prank(FOUNDER);
        token.transfer(OTHER, 100 ether);
        require(token.totalSupply() == supplyBefore, "transfer changed supply");
    }

    function testRejectsZeroSpenderOnApprove() public {
        vm.prank(FOUNDER);
        vm.expectRevert(MAVR.ZeroAddress.selector);
        token.approve(address(0), 1);
    }

    function testTransferFromCannotExceedAllowance() public {
        vm.prank(FOUNDER);
        token.approve(address(this), 5 ether);
        vm.expectRevert(MAVR.InsufficientAllowance.selector);
        token.transferFrom(FOUNDER, OTHER, 6 ether);
        require(token.balanceOf(FOUNDER) == 150_000_000 ether, "failed transfer changed balance");
    }

    function testTransferToSelfPreservesBalanceAndSupply() public {
        uint256 balanceBefore = token.balanceOf(FOUNDER);
        uint256 supplyBefore = token.totalSupply();
        vm.prank(FOUNDER);
        token.transfer(FOUNDER, 10 ether);
        require(token.balanceOf(FOUNDER) == balanceBefore, "self transfer changed balance");
        require(token.totalSupply() == supplyBefore, "self transfer changed supply");
    }

}
