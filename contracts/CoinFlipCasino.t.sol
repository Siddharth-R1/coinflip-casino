// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "./CoinFlipCasino.sol";

contract CoinFlipCasinoTest is Test {
    CoinFlipCasino casino;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        casino = new CoinFlipCasino();
    }

    function testRegister() public {
        vm.prank(alice);
        casino.register("Alice");

        (string memory name, uint256 balance,,,,,,,, bool registered,) = casino.getPlayer(alice);
        assertEq(name, "Alice");
        assertEq(balance, 1000 ether);
        assertTrue(registered);
    }

    function testCannotRegisterTwice() public {
        vm.prank(alice);
        casino.register("Alice");
        vm.prank(alice);
        vm.expectRevert("Already registered");
        casino.register("Alice2");
    }

    function testNameLimits() public {
        vm.prank(alice);
        vm.expectRevert("Name: 1-20 chars");
        casino.register("");

        vm.prank(bob);
        vm.expectRevert("Name: 1-20 chars");
        casino.register("ThisNameIsWayTooLongForTheSystem");
    }

    function testChangeName() public {
        vm.prank(alice);
        casino.register("Alice");
        vm.prank(alice);
        casino.changeName("AliceV2");

        (string memory name,,,,,,,,,,) = casino.getPlayer(alice);
        assertEq(name, "AliceV2");
    }

    function testFlipRequiresRegistration() public {
        vm.prank(alice);
        vm.expectRevert("Register first");
        casino.flip(true, 10 ether);
    }

    function testFlipMinBet() public {
        vm.prank(alice);
        casino.register("Alice");
        vm.prank(alice);
        vm.expectRevert("Minimum bet is 1 token");
        casino.flip(true, 0.5 ether);
    }

    function testFlipInsufficientBalance() public {
        vm.prank(alice);
        casino.register("Alice");
        vm.prank(alice);
        vm.expectRevert("Insufficient balance");
        casino.flip(true, 1001 ether);
    }

    function testFlipUpdatesStats() public {
        vm.prank(alice);
        casino.register("Alice");

        vm.prank(alice);
        casino.flip(true, 10 ether);

        (, uint256 balance, uint256 wins, uint256 losses,,,,,,,) = casino.getPlayer(alice);

        assertTrue(balance == 1010 ether || balance == 990 ether);
        assertTrue(wins + losses == 1);
        assertEq(casino.totalFlips(), 1);
    }

    function testMultipleFlips() public {
        vm.prank(alice);
        casino.register("Alice");

        for (uint256 i = 0; i < 5; i++) {
            vm.roll(block.number + 1 + i);
            vm.prank(alice);
            casino.flip(true, 1 ether);
        }

        (, , uint256 wins, uint256 losses,,,,,,,) = casino.getPlayer(alice);
        assertEq(wins + losses, 5);
        assertEq(casino.totalFlips(), 5);
    }

    function testLeaderboard() public {
        vm.prank(alice);
        casino.register("Alice");
        vm.prank(bob);
        casino.register("Bob");

        assertEq(casino.getPlayerCount(), 2);

        (address[] memory addrs, string[] memory names, uint256[] memory balances,,) = casino.getLeaderboard();
        assertEq(addrs.length, 2);
        assertEq(balances[0], 1000 ether);
        assertTrue(bytes(names[0]).length > 0);
    }

    function testRecentFlips() public {
        vm.prank(alice);
        casino.register("Alice");

        for (uint256 i = 0; i < 3; i++) {
            vm.roll(block.number + 1 + i);
            vm.prank(alice);
            casino.flip(true, 1 ether);
        }

        CoinFlipCasino.FlipResult[] memory recent = casino.getRecentFlips(2);
        assertEq(recent.length, 2);
    }

    function testEmitCoinFlipped() public {
        vm.prank(alice);
        casino.register("Alice");
        vm.prank(alice);
        vm.recordLogs();
        casino.flip(true, 10 ether);
        Vm.Log[] memory entries = vm.getRecordedLogs();
        assertTrue(entries.length >= 1);
    }

    function testStartingBalance() public view {
        assertEq(casino.STARTING_BALANCE(), 1000 ether);
    }

    function testPlayerCount() public {
        assertEq(casino.getPlayerCount(), 0);
        vm.prank(alice);
        casino.register("Alice");
        assertEq(casino.getPlayerCount(), 1);
        vm.prank(bob);
        casino.register("Bob");
        assertEq(casino.getPlayerCount(), 2);
    }
}
