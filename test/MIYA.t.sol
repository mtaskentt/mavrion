// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MIYA} from "../contracts/MIYA.sol";

contract MIYATest {
    function testFixedSupplyAndAllocations() public {
        address founder = address(0x1001);
        address rewards = address(0x1002);
        address earlySale = address(0x1003);
        address publicReserve = address(0x1004);

        MIYA token = new MIYA(founder, rewards, earlySale, publicReserve);

        require(token.totalSupply() == 100_000_000_000 ether, "wrong total supply");
        require(token.decimals() == 18, "wrong decimals");
        require(keccak256(bytes(token.name())) == keccak256(bytes("MIYA")), "wrong name");
        require(keccak256(bytes(token.symbol())) == keccak256(bytes("MIYA")), "wrong symbol");
        require(token.balanceOf(founder) == 25_000_000_000 ether, "wrong founder allocation");
        require(token.balanceOf(rewards) == 10_000_000_000 ether, "wrong rewards allocation");
        require(token.balanceOf(earlySale) == 15_000_000_000 ether, "wrong early-sale allocation");
        require(token.balanceOf(publicReserve) == 50_000_000_000 ether, "wrong public allocation");
    }

    function testZeroAddressRejected() public {
        bool reverted = false;
        try new MIYA(address(0), address(0x1002), address(0x1003), address(0x1004)) returns (MIYA token) {
            token;
        } catch {
            reverted = true;
        }
        require(reverted, "zero address must be rejected");
    }
}
