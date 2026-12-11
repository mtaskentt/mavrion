// SPDX-License-Identifier: MIT
pragma solidity ^0.8.31;

interface IERC20Minimal {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address to, uint256 amount) external returns (bool);
    function allowance(address tokenOwner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

/**
 * @title MAVRION (MAVR)
 * @notice Fixed-supply TRC-20 token with six fixed genesis allocations.
 * @dev All allocations are assigned once in the constructor. There is no
 *      owner, admin, public mint, pause, blacklist, or upgrade function.
 *      Allocation wallets are not automatically time-locked by this token.
 */
contract MAVR is IERC20Minimal {
    string public constant name = "MAVRION";
    string public constant symbol = "MAVR";
    uint8 public constant decimals = 18;

    uint256 public constant FOUNDER_ALLOCATION = 37_500_000 * 10 ** 18;
    uint256 public constant COMMUNITY_ALLOCATION = 37_500_000 * 10 ** 18;
    uint256 public constant TREASURY_ALLOCATION = 22_500_000 * 10 ** 18;
    uint256 public constant DEVELOPMENT_ALLOCATION = 22_500_000 * 10 ** 18;
    uint256 public constant LIQUIDITY_ALLOCATION = 22_500_000 * 10 ** 18;
    uint256 public constant STRATEGIC_ALLOCATION = 7_500_000 * 10 ** 18;
    uint256 public constant TOTAL_SUPPLY = 150_000_000 * 10 ** 18;

    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;
    uint256 private _totalSupply;

    error ZeroAddress();
    error DuplicateWallet();
    error InsufficientBalance();
    error InsufficientAllowance();

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor(
        address founderWallet,
        address communityWallet,
        address treasuryWallet,
        address developmentWallet,
        address liquidityWallet,
        address strategicWallet
    ) {
        address[6] memory wallets = [
            founderWallet,
            communityWallet,
            treasuryWallet,
            developmentWallet,
            liquidityWallet,
            strategicWallet
        ];

        for (uint256 i = 0; i < wallets.length; i++) {
            if (wallets[i] == address(0)) revert ZeroAddress();
            for (uint256 j = i + 1; j < wallets.length; j++) {
                if (wallets[i] == wallets[j]) revert DuplicateWallet();
            }
        }

        _mint(founderWallet, FOUNDER_ALLOCATION);
        _mint(communityWallet, COMMUNITY_ALLOCATION);
        _mint(treasuryWallet, TREASURY_ALLOCATION);
        _mint(developmentWallet, DEVELOPMENT_ALLOCATION);
        _mint(liquidityWallet, LIQUIDITY_ALLOCATION);
        _mint(strategicWallet, STRATEGIC_ALLOCATION);
    }

    function totalSupply() external view override returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) external view override returns (uint256) {
        return _balances[account];
    }

    function transfer(address to, uint256 amount) external override returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function allowance(address tokenOwner, address spender) external view override returns (uint256) {
        return _allowances[tokenOwner][spender];
    }

    function approve(address spender, uint256 amount) external override returns (bool) {
        if (spender == address(0)) revert ZeroAddress();
        _allowances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external override returns (bool) {
        uint256 currentAllowance = _allowances[from][msg.sender];
        if (currentAllowance < amount) revert InsufficientAllowance();

        unchecked {
            _allowances[from][msg.sender] = currentAllowance - amount;
        }
        emit Approval(from, msg.sender, _allowances[from][msg.sender]);
        _transfer(from, to, amount);
        return true;
    }

    function _transfer(address from, address to, uint256 amount) internal {
        if (to == address(0)) revert ZeroAddress();
        uint256 fromBalance = _balances[from];
        if (fromBalance < amount) revert InsufficientBalance();

        unchecked {
            _balances[from] = fromBalance - amount;
            _balances[to] += amount;
        }
        emit Transfer(from, to, amount);
    }

    function _mint(address to, uint256 amount) internal {
        _totalSupply += amount;
        unchecked {
            _balances[to] += amount;
        }
        emit Transfer(address(0), to, amount);
    }
}
