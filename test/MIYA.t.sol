// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MIYA} from "../contracts/MIYA.sol";

contract MIYATest {
    function testFixedSupplyAndTwoWalletAllocations() public {
        address founder = address(0x1001);
        address general = address(0x1002);
        MIYA token = new MIYA(founder, general);

        require(token.totalSupply() == 100_000_000_000 ether, "wrong total supply");
        require(token.decimals() == 18, "wrong decimals");
        require(keccak256(bytes(token.name())) == keccak256(bytes("MIYA")), "wrong name");
        require(keccak256(bytes(token.symbol())) == keccak256(bytes("MIYA")), "wrong symbol");
        require(token.balanceOf(founder) == 25_000_000_000 ether, "wrong founder allocation");
        require(token.balanceOf(general) == 75_000_000_000 ether, "wrong general allocation");
        require(token.REWARDS_ALLOCATION() == 10_000_000_000 ether, "wrong rewards sub-allocation");
        require(token.EARLY_SALE_ALLOCATION() == 15_000_000_000 ether, "wrong early-sale sub-allocation");
        require(token.PUBLIC_ALLOCATION() == 50_000_000_000 ether, "wrong public sub-allocation");
    }

    function testConfirmedFounderAndGeneralWalletAllocations() public {
        address founder = address(uint160(0x3720975b0c034ba6427cc3398048504bc7b54243));
        address general = address(uint160(0xb6cd17af9f373edf319a27c723c2175e7a32145a));
        MIYA token = new MIYA(founder, general);

        require(token.totalSupply() == 100_000_000_000 ether, "wrong total supply");
        require(token.balanceOf(founder) == 25_000_000_000 ether, "wrong founder wallet balance");
        require(token.balanceOf(general) == 75_000_000_000 ether, "wrong general wallet balance");
    }

    function testZeroAddressRejected() public {
        bool reverted = false;
        try new MIYA(address(0), address(0x1002)) returns (MIYA token) {
            token;
        } catch {
            reverted = true;
        }
        require(reverted, "zero address must be rejected");
    }

    function testSameWalletRejected() public {
        address wallet = address(0x1001);
        bool reverted = false;
        try new MIYA(wallet, wallet) returns (MIYA token) {
            token;
        } catch {
            reverted = true;
        }
        require(reverted, "same wallet must be rejected");
    }
}
