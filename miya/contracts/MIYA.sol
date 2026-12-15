// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title MIYA
/// @notice Fixed-supply MIYA token. No owner, mint, tax, blacklist, pause,
///         transfer restriction, or upgrade mechanism is included.
contract MIYA is ERC20 {
    uint256 public constant FOUNDER_ALLOCATION = 25_000_000_000 ether;
    uint256 public constant PROJECT_ALLOCATION = 75_000_000_000 ether;
    uint256 public constant TOTAL_SUPPLY = 100_000_000_000 ether;

    error InvalidWallet();
    error WalletsMustBeDifferent();

    /// @param founderWallet The founder's independently controlled wallet.
    /// @param projectWallet The single project wallet for community, early-sale,
    ///        and staged market allocations.
    constructor(address founderWallet, address projectWallet)
        ERC20("MIYA", "MIYA")
    {
        if (founderWallet == address(0) || projectWallet == address(0)) {
            revert InvalidWallet();
        }
        if (founderWallet == projectWallet) {
            revert WalletsMustBeDifferent();
        }

        _mint(founderWallet, FOUNDER_ALLOCATION);
        _mint(projectWallet, PROJECT_ALLOCATION);
    }
}
