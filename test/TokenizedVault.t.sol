// SPDX-License-Identifier: MIT
pragma solidity ^0.8.31;

import {Test, console2} from "forge-std/Test.sol";
import {TokenizedVault} from "../src/TokenizedVault.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @dev Simple mintable ERC20 for testing
contract MockERC20 is ERC20 {
    constructor() ERC20("Mock Token", "MOCK") {}

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract TokenizedVaultTest is Test {
    TokenizedVault public vault;
    MockERC20 public token;

    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    uint256 constant INITIAL_BALANCE = 1_000_000e18;

    function setUp() public {
        token = new MockERC20();
        vault = new TokenizedVault(address(token));

        // Fund users
        token.mint(alice, INITIAL_BALANCE);
        token.mint(bob, INITIAL_BALANCE);

        // Approve vault
        vm.prank(alice);
        token.approve(address(vault), type(uint256).max);

        vm.prank(bob);
        token.approve(address(vault), type(uint256).max);
    }

    // ──────────────────────────────────────────────
    // Constructor
    // ──────────────────────────────────────────────

    function test_Constructor_SetsToken() public view {
        assertEq(address(vault.token()), address(token));
    }

    // ──────────────────────────────────────────────
    // Deposit – first deposit (totalSupply == 0)
    // ──────────────────────────────────────────────

    function test_Deposit_FirstDeposit_Mints1to1Shares() public {
        uint256 amount = 100e18;

        vm.prank(alice);
        vault.deposit(amount);

        assertEq(vault.balanceOf(alice), amount);
        assertEq(vault.totalSupply(), amount);
        assertEq(token.balanceOf(address(vault)), amount);
        assertEq(token.balanceOf(alice), INITIAL_BALANCE - amount);
    }

    function test_Deposit_FirstDeposit_ZeroAmount() public {
        vm.prank(alice);
        vault.deposit(0);

        assertEq(vault.balanceOf(alice), 0);
        assertEq(vault.totalSupply(), 0);
        assertEq(token.balanceOf(address(vault)), 0);
    }

    // ──────────────────────────────────────────────
    // Deposit – subsequent deposits (totalSupply > 0)
    // ──────────────────────────────────────────────

    function test_Deposit_Subsequent_CalculatesSharesCorrectly() public {
        // Alice deposits first
        uint256 aliceAmount = 100e18;
        vm.prank(alice);
        vault.deposit(aliceAmount);

        // Bob deposits later
        uint256 bobAmount = 50e18;
        vm.prank(bob);
        vault.deposit(bobAmount);

        // shares = (amount * totalSupply) / token.balanceOf(vault)
        assertEq(vault.balanceOf(bob), 50e18);
        assertEq(vault.totalSupply(), 150e18);
        assertEq(token.balanceOf(address(vault)), 150e18);
    }

    function test_Deposit_MultipleUsers_ProportionalShares() public {
        vm.prank(alice);
        vault.deposit(200e18);

        vm.prank(bob);
        vault.deposit(100e18);

        assertEq(vault.balanceOf(alice), 200e18);
        assertEq(vault.balanceOf(bob), 100e18);
        assertEq(vault.totalSupply(), 300e18);
        assertEq(token.balanceOf(address(vault)), 300e18);
    }

    // ──────────────────────────────────────────────
    // Withdraw
    // ──────────────────────────────────────────────

    function test_Withdraw_FullAmount() public {
        uint256 amount = 100e18;

        vm.prank(alice);
        vault.deposit(amount);

        uint256 shares = vault.balanceOf(alice);

        vm.prank(alice);
        vault.withdraw(shares);

        assertEq(vault.balanceOf(alice), 0);
        assertEq(vault.totalSupply(), 0);
        assertEq(token.balanceOf(address(vault)), 0);
        assertEq(token.balanceOf(alice), INITIAL_BALANCE);
    }

    function test_Withdraw_Partial() public {
        uint256 amount = 100e18;

        vm.prank(alice);
        vault.deposit(amount);

        uint256 sharesToWithdraw = 40e18;

        vm.prank(alice);
        vault.withdraw(sharesToWithdraw);

        assertEq(vault.balanceOf(alice), 60e18);
        assertEq(vault.totalSupply(), 60e18);
        assertEq(token.balanceOf(address(vault)), 60e18);
        assertEq(token.balanceOf(alice), INITIAL_BALANCE - 60e18);
    }

    function test_Withdraw_AfterMultipleDeposits() public {
        vm.prank(alice);
        vault.deposit(100e18);

        vm.prank(bob);
        vault.deposit(100e18);

        // Alice withdraws half of her shares
        vm.prank(alice);
        vault.withdraw(50e18);

        assertEq(vault.balanceOf(alice), 50e18);
        assertEq(vault.balanceOf(bob), 100e18);
        assertEq(vault.totalSupply(), 150e18);
        assertEq(token.balanceOf(address(vault)), 150e18);
        assertEq(token.balanceOf(alice), INITIAL_BALANCE - 50e18);
    }

    function test_Withdraw_AllSharesFromOneUser_LeavesOthers() public {
        vm.prank(alice);
        vault.deposit(100e18);

        vm.prank(bob);
        vault.deposit(200e18);

        // Alice withdraws everything
        uint256 aliceShares = vault.balanceOf(alice);
        vm.prank(alice);
        vault.withdraw(aliceShares);

        assertEq(vault.balanceOf(alice), 0);
        assertEq(vault.balanceOf(bob), 200e18);
        assertEq(vault.totalSupply(), 200e18);
        assertEq(token.balanceOf(address(vault)), 200e18);
    }

    // ──────────────────────────────────────────────
    // Edge cases & Reverts
    // ──────────────────────────────────────────────

    function test_Withdraw_MoreSharesThanOwned_Reverts() public {
        vm.prank(alice);
        vault.deposit(100e18);

        // Alice has 100 shares, tries to burn 101
        vm.prank(alice);
        vm.expectRevert(); // underflow in _burn
        vault.withdraw(101e18);
    }

    function test_Withdraw_WhenTotalSupplyZero_Reverts() public {
        // No deposits yet → totalSupply == 0 → division by zero
        vm.prank(alice);
        vm.expectRevert(); // division by zero
        vault.withdraw(1);
    }

    function test_Deposit_WithoutApproval_Reverts() public {
        address charlie = makeAddr("charlie");
        token.mint(charlie, 100e18);
        // No approve

        vm.prank(charlie);
        vm.expectRevert();
        vault.deposit(50e18);
    }

    function test_Deposit_InsufficientBalance_Reverts() public {
        address charlie = makeAddr("charlie");
        token.mint(charlie, 10e18);

        vm.prank(charlie);
        token.approve(address(vault), type(uint256).max);

        vm.prank(charlie);
        vm.expectRevert();
        vault.deposit(20e18); // more than balance
    }

    // ──────────────────────────────────────────────
    // Integration / Round-trip
    // ──────────────────────────────────────────────

    function test_DepositAndWithdraw_RoundTrip() public {
        uint256 amount = 500e18;

        uint256 aliceBefore = token.balanceOf(alice);

        vm.prank(alice);
        vault.deposit(amount);

        uint256 shares = vault.balanceOf(alice);

        vm.prank(alice);
        vault.withdraw(shares);

        assertEq(token.balanceOf(alice), aliceBefore);
        assertEq(vault.totalSupply(), 0);
        assertEq(token.balanceOf(address(vault)), 0);
    }

    function test_MultipleUsers_DepositWithdrawIndependently() public {
        // Alice deposits
        vm.prank(alice);
        vault.deposit(100e18);

        // Bob deposits
        vm.prank(bob);
        vault.deposit(200e18);

        // Alice withdraws all her shares
        uint256 aliceShares = vault.balanceOf(alice);
        vm.prank(alice);
        vault.withdraw(aliceShares);

        assertEq(vault.balanceOf(alice), 0);
        assertEq(vault.balanceOf(bob), 200e18);
        assertEq(vault.totalSupply(), 200e18);
        assertEq(token.balanceOf(alice), INITIAL_BALANCE);
        assertEq(token.balanceOf(address(vault)), 200e18);

        // Bob withdraws all
        uint256 bobShares = vault.balanceOf(bob);
        vm.prank(bob);
        vault.withdraw(bobShares);

        assertEq(vault.totalSupply(), 0);
        assertEq(token.balanceOf(address(vault)), 0);
        assertEq(token.balanceOf(bob), INITIAL_BALANCE);
    }

    // ──────────────────────────────────────────────
    // View functions coverage
    // ──────────────────────────────────────────────

    function test_ViewFunctions() public {
        assertEq(vault.totalSupply(), 0);
        assertEq(vault.balanceOf(alice), 0);

        vm.prank(alice);
        vault.deposit(123e18);

        assertEq(vault.totalSupply(), 123e18);
        assertEq(vault.balanceOf(alice), 123e18);
        assertEq(address(vault.token()), address(token));
    }
}