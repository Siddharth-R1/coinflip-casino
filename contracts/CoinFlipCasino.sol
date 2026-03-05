// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CoinFlipCasino {

    uint256 public constant STARTING_BALANCE = 1000 ether;
    uint256 public constant MIN_BET = 1 ether;

    struct Player {
        string name;
        uint256 balance;
        uint256 totalWins;
        uint256 totalLosses;
        uint256 totalWagered;
        uint256 totalEarned;
        uint256 currentStreak;
        uint256 bestStreak;
        uint256 biggestWin;
        bool isRegistered;
        uint256 joinedAt;
    }

    struct FlipResult {
        address player;
        bool choseHeads;
        bool wasHeads;
        bool won;
        uint256 amount;
        uint256 timestamp;
    }

    mapping(address => Player) public players;
    address[] public playerAddresses;
    FlipResult[] public flipHistory;

    uint256 public totalFlips;
    uint256 public totalWagered;

    event PlayerRegistered(address indexed player, string name);
    event CoinFlipped(
        address indexed player,
        bool choseHeads,
        bool result,
        bool won,
        uint256 amount,
        uint256 newBalance
    );
    event NameChanged(address indexed player, string newName);

    function register(string calldata _name) external {
        require(!players[msg.sender].isRegistered, "Already registered");
        require(bytes(_name).length > 0 && bytes(_name).length <= 20, "Name: 1-20 chars");

        players[msg.sender] = Player({
            name: _name,
            balance: STARTING_BALANCE,
            totalWins: 0,
            totalLosses: 0,
            totalWagered: 0,
            totalEarned: 0,
            currentStreak: 0,
            bestStreak: 0,
            biggestWin: 0,
            isRegistered: true,
            joinedAt: block.timestamp
        });

        playerAddresses.push(msg.sender);
        emit PlayerRegistered(msg.sender, _name);
    }

    function changeName(string calldata _newName) external {
        require(players[msg.sender].isRegistered, "Not registered");
        require(bytes(_newName).length > 0 && bytes(_newName).length <= 20, "Name: 1-20 chars");
        players[msg.sender].name = _newName;
        emit NameChanged(msg.sender, _newName);
    }

    function flip(bool _chooseHeads, uint256 _betAmount) external {
        Player storage player = players[msg.sender];
        require(player.isRegistered, "Register first");
        require(_betAmount >= MIN_BET, "Minimum bet is 1 token");
        require(_betAmount <= player.balance, "Insufficient balance");

        bool isHeads = _generateRandom() % 2 == 0;
        bool won = (_chooseHeads == isHeads);

        if (won) {
            player.balance += _betAmount;
            player.totalWins += 1;
            player.totalEarned += _betAmount;
            player.currentStreak += 1;

            if (player.currentStreak > player.bestStreak) {
                player.bestStreak = player.currentStreak;
            }
            if (_betAmount > player.biggestWin) {
                player.biggestWin = _betAmount;
            }
        } else {
            player.balance -= _betAmount;
            player.totalLosses += 1;
            player.currentStreak = 0;
        }

        player.totalWagered += _betAmount;
        totalFlips += 1;
        totalWagered += _betAmount;

        if (flipHistory.length < 200) {
            flipHistory.push(FlipResult({
                player: msg.sender,
                choseHeads: _chooseHeads,
                wasHeads: isHeads,
                won: won,
                amount: _betAmount,
                timestamp: block.timestamp
            }));
        }

        emit CoinFlipped(msg.sender, _chooseHeads, isHeads, won, _betAmount, player.balance);
    }

    function _generateRandom() private view returns (uint256) {
        return uint256(keccak256(abi.encodePacked(
            blockhash(block.number - 1),
            block.timestamp,
            msg.sender,
            totalFlips
        )));
    }

    function getPlayer(address _addr) external view returns (
        string memory name,
        uint256 balance,
        uint256 wins,
        uint256 losses,
        uint256 wagered,
        uint256 earned,
        uint256 streak,
        uint256 bestStreak,
        uint256 biggestWin,
        bool registered,
        uint256 joinedAt
    ) {
        Player storage p = players[_addr];
        return (
            p.name, p.balance, p.totalWins, p.totalLosses,
            p.totalWagered, p.totalEarned, p.currentStreak,
            p.bestStreak, p.biggestWin, p.isRegistered, p.joinedAt
        );
    }

    function getPlayerCount() external view returns (uint256) {
        return playerAddresses.length;
    }

    function getLeaderboard() external view returns (
        address[] memory addresses,
        string[] memory names,
        uint256[] memory balances,
        uint256[] memory wins,
        uint256[] memory losses
    ) {
        uint256 len = playerAddresses.length;
        addresses = new address[](len);
        names = new string[](len);
        balances = new uint256[](len);
        wins = new uint256[](len);
        losses = new uint256[](len);

        for (uint256 i = 0; i < len; i++) {
            address addr = playerAddresses[i];
            Player storage p = players[addr];
            addresses[i] = addr;
            names[i] = p.name;
            balances[i] = p.balance;
            wins[i] = p.totalWins;
            losses[i] = p.totalLosses;
        }

        for (uint256 i = 0; i < len; i++) {
            for (uint256 j = i + 1; j < len; j++) {
                if (balances[j] > balances[i]) {
                    (addresses[i], addresses[j]) = (addresses[j], addresses[i]);
                    (names[i], names[j]) = (names[j], names[i]);
                    (balances[i], balances[j]) = (balances[j], balances[i]);
                    (wins[i], wins[j]) = (wins[j], wins[i]);
                    (losses[i], losses[j]) = (losses[j], losses[i]);
                }
            }
        }
    }

    function getRecentFlips(uint256 _count) external view returns (FlipResult[] memory) {
        uint256 total = flipHistory.length;
        if (_count > total) _count = total;

        FlipResult[] memory recent = new FlipResult[](_count);
        for (uint256 i = 0; i < _count; i++) {
            recent[i] = flipHistory[total - 1 - i];
        }
        return recent;
    }
}
