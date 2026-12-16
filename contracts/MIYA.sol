// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @title MIYA
 * @notice Fixed-supply MIYA token for BNB Smart Chain (BEP-20 compatible).
 * @dev No owner, mint, burn, tax, blacklist, pause, or transfer restriction.
 *      Founder allocation goes to the founder wallet; all other allocations
 *      are held in one general wallet and tracked by published accounting.
 *      Review and independently audit before any mainnet deployment.
 */
contract MIYA is ERC20 {
    uint256 public constant TOTAL_SUPPLY = 100_000_000_000 ether;
    uint256 public constant FOUNDER_ALLOCATION = 25_000_000_000 ether;
    uint256 public constant REWARDS_ALLOCATION = 10_000_000_000 ether;
    uint256 public constant EARLY_SALE_ALLOCATION = 15_000_000_000 ether;
    uint256 public constant PUBLIC_ALLOCATION = 50_000_000_000 ether;
    uint256 public constant GENERAL_ALLOCATION =
        REWARDS_ALLOCATION + EARLY_SALE_ALLOCATION + PUBLIC_ALLOCATION;

    error ZeroAddress();
    error DuplicateAllocationWallet();

    constructor(address founderWallet, address generalWallet)
        ERC20("MIYA", "MIYA")
    {
        if (founderWallet == address(0) || generalWallet == address(0)) {
            revert ZeroAddress();
        }
        if (founderWallet == generalWallet) revert DuplicateAllocationWallet();

        _mint(founderWallet, FOUNDER_ALLOCATION);
        _mint(generalWallet, GENERAL_ALLOCATION);
        assert(totalSupply() == TOTAL_SUPPLY);
    }
}