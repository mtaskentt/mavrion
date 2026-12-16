// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @title MIYA
 * @notice Fixed-supply MIYA token for BNB Smart Chain (BEP-20 compatible).
 * @dev No owner, mint, burn, tax, blacklist, pause, or transfer restriction.
 *      Supply is minted once at deployment to the four disclosed allocation wallets.
 *      Review and independently audit before any mainnet deployment.
 */
contract MIYA is ERC20 {
    uint256 public constant TOTAL_SUPPLY = 100_000_000_000 ether;

    uint256 public constant FOUNDER_ALLOCATION = 25_000_000_000 ether;
    uint256 public constant REWARDS_ALLOCATION = 10_000_000_000 ether;
    uint256 public constant EARLY_SALE_ALLOCATION = 15_000_000_000 ether;
    uint256 public constant PUBLIC_ALLOCATION = 50_000_000_000 ether;

    error ZeroAddress();
    error DuplicateAllocationWallet();

    constructor(
        address founderWallet,
        address rewardsWallet,
        address earlySaleWallet,
        address publicReserveWallet
    ) ERC20("MIYA", "MIYA") {
        if (
            founderWallet == address(0) ||
            rewardsWallet == address(0) ||
            earlySaleWallet == address(0) ||
            publicReserveWallet == address(0)
        ) revert ZeroAddress();

        if (
            founderWallet == rewardsWallet ||
            founderWallet == earlySaleWallet ||
            founderWallet == publicReserveWallet ||
            rewardsWallet == earlySaleWallet ||
            rewardsWallet == publicReserveWallet ||
            earlySaleWallet == publicReserveWallet
        ) revert DuplicateAllocationWallet();

        _mint(founderWallet, FOUNDER_ALLOCATION);
        _mint(rewardsWallet, REWARDS_ALLOCATION);
        _mint(earlySaleWallet, EARLY_SALE_ALLOCATION);
        _mint(publicReserveWallet, PUBLIC_ALLOCATION);

        assert(totalSupply() == TOTAL_SUPPLY);
    }
}
