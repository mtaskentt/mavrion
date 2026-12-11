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
    address private constant COMMUNITY = address(0xCA11);
    address private constant TREASURY = address(0x7EA5);
    address private constant DEVELOPMENT = address(0xDE7);
    address private constant LIQUIDITY = address(0x119);
    address private constant STRATEGIC = address(0x57A7);
    address private constant OTHER = address(0xB0B);

    MAVR private token;

    function setUp() public {
        token = new MAVR(FOUNDER, COMMUNITY, TREASURY, DEVELOPMENT, LIQUIDITY, STRATEGIC);
    }

    function testFixedSupplyAndSixAllocations() public view {
        require(token.totalSupply() == 150_000_000 ether, "wrong total supply");
        require(token.balanceOf(FOUNDER) == 37_500_000 ether, "founder allocation wrong");
        require(token.balanceOf(COMMUNITY) == 37_500_000 ether, "community allocation wrong");
        require(token.balanceOf(TREASURY) == 22_500_000 ether, "treasury allocation wrong");
        require(token.balanceOf(DEVELOPMENT) == 22_500_000 ether, "development allocation wrong");
        require(token.balanceOf(LIQUIDITY) == 22_500_000 ether, "liquidity allocation wrong");
        require(token.balanceOf(STRATEGIC) == 7_500_000 ether, "strategic allocation wrong");
        require(token.balanceOf(OTHER) == 0, "unexpected balance");
        require(token.decimals() == 18, "wrong decimals");
        require(keccak256(bytes(token.name())) == keccak256(bytes("MAVRION")), "wrong name");
        require(keccak256(bytes(token.symbol())) == keccak256(bytes("MAVR")), "wrong symbol");
    }

    function testTransfer() public {
        vm.prank(FOUNDER);
        require(token.transfer(OTHER, 25 ether), "transfer returned false");
        require(token.balanceOf(FOUNDER) == 37_500_000 ether - 25 ether, "sender balance wrong");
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
        token.transfer(OTHER, 37_500_001 ether);
    }

    function testRejectsInsufficientAllowance() public {
        vm.prank(FOUNDER);
        vm.expectRevert(MAVR.InsufficientAllowance.selector);
        token.transferFrom(FOUNDER, OTHER, 1);
    }

    function testRejectsZeroWalletInConstructor() public {
        vm.expectRevert(MAVR.ZeroAddress.selector);
        new MAVR(address(0), COMMUNITY, TREASURY, DEVELOPMENT, LIQUIDITY, STRATEGIC);
    }

    function testRejectsDuplicateWallets() public {
        vm.expectRevert(MAVR.DuplicateWallet.selector);
        new MAVR(FOUNDER, FOUNDER, TREASURY, DEVELOPMENT, LIQUIDITY, STRATEGIC);
    }

    function testRejectsDuplicateTreasuryAndDevelopmentWallets() public {
        vm.expectRevert(MAVR.DuplicateWallet.selector);
        new MAVR(FOUNDER, COMMUNITY, TREASURY, TREASURY, LIQUIDITY, STRATEGIC);
    }

    function testRejectsDuplicateDevelopmentAndLiquidityWallets() public {
        vm.expectRevert(MAVR.DuplicateWallet.selector);
        new MAVR(FOUNDER, COMMUNITY, TREASURY, DEVELOPMENT, DEVELOPMENT, STRATEGIC);
    }

    function testRejectsDuplicateLiquidityAndStrategicWallets() public {
        vm.expectRevert(MAVR.DuplicateWallet.selector);
        new MAVR(FOUNDER, COMMUNITY, TREASURY, DEVELOPMENT, LIQUIDITY, LIQUIDITY);
    }

    function testRejectsDuplicateFounderAndStrategicWallets() public {
        vm.expectRevert(MAVR.DuplicateWallet.selector);
        new MAVR(FOUNDER, COMMUNITY, TREASURY, DEVELOPMENT, LIQUIDITY, FOUNDER);
    }

    function testRejectsDuplicateCommunityAndStrategicWallets() public {
        vm.expectRevert(MAVR.DuplicateWallet.selector);
        new MAVR(FOUNDER, COMMUNITY, TREASURY, DEVELOPMENT, LIQUIDITY, COMMUNITY);
    }

    function testRejectsZeroCommunityWalletInConstructor() public {
        vm.expectRevert(MAVR.ZeroAddress.selector);
        new MAVR(FOUNDER, address(0), TREASURY, DEVELOPMENT, LIQUIDITY, STRATEGIC);
    }

    function testRejectsZeroTreasuryWalletInConstructor() public {
        vm.expectRevert(MAVR.ZeroAddress.selector);
        new MAVR(FOUNDER, COMMUNITY, address(0), DEVELOPMENT, LIQUIDITY, STRATEGIC);
    }

    function testRejectsZeroDevelopmentWalletInConstructor() public {
        vm.expectRevert(MAVR.ZeroAddress.selector);
        new MAVR(FOUNDER, COMMUNITY, TREASURY, address(0), LIQUIDITY, STRATEGIC);
    }

    function testRejectsZeroLiquidityWalletInConstructor() public {
        vm.expectRevert(MAVR.ZeroAddress.selector);
        new MAVR(FOUNDER, COMMUNITY, TREASURY, DEVELOPMENT, address(0), STRATEGIC);
    }

    function testRejectsZeroStrategicWalletInConstructor() public {
        vm.expectRevert(MAVR.ZeroAddress.selector);
        new MAVR(FOUNDER, COMMUNITY, TREASURY, DEVELOPMENT, LIQUIDITY, address(0));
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
        require(token.balanceOf(FOUNDER) == 37_500_000 ether, "failed transfer changed balance");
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
