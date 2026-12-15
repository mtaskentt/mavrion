// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {MIYA} from "../contracts/MIYA.sol";

interface Vm {
    function prank(address msgSender) external;
}

contract MIYATest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address internal constant FOUNDER = address(0xA11CE);
    address internal constant PROJECT = address(0xB0B);
    address internal constant USER = address(0xCAFE);

    function testTokenMetadata() public {
        MIYA token = new MIYA(FOUNDER, PROJECT);
        require(keccak256(bytes(token.name())) == keccak256(bytes("MIYA")), "name");
        require(keccak256(bytes(token.symbol())) == keccak256(bytes("MIYA")), "symbol");
        require(token.decimals() == 18, "decimals");
    }

    function testFixedSupplyAndAllocations() public {
        MIYA token = new MIYA(FOUNDER, PROJECT);
        require(token.totalSupply() == 100_000_000_000 ether, "total supply");
        require(token.balanceOf(FOUNDER) == 25_000_000_000 ether, "founder allocation");
        require(token.balanceOf(PROJECT) == 75_000_000_000 ether, "project allocation");
    }

    function testStandardTransferHasNoTokenTax() public {
        MIYA token = new MIYA(FOUNDER, PROJECT);
        vm.prank(FOUNDER);
        token.transfer(USER, 1_000 ether);
        require(token.balanceOf(USER) == 1_000 ether, "recipient amount");
        require(token.balanceOf(FOUNDER) == 25_000_000_000 ether - 1_000 ether, "sender amount");
    }

    function testProjectWalletCanDistributeTokens() public {
        MIYA token = new MIYA(FOUNDER, PROJECT);
        vm.prank(PROJECT);
        token.transfer(USER, 10_000 ether);
        require(token.balanceOf(USER) == 10_000 ether, "community transfer");
        require(token.balanceOf(PROJECT) == 75_000_000_000 ether - 10_000 ether, "project balance");
    }
}
