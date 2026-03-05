# 🪙 CoinFlip Casino — Blockchain Coin Flip Game

> A fully on-chain coin flip casino built on Ethereum. Register, get 1,000 free tokens, and flip to win. Features live leaderboards, win streaks, and a premium casino-themed UI.

**🌐 Live App:** [casinochain.vercel.app](https://casinochain.vercel.app)

---

## ✨ Features

| Feature | Description |
|---|---|
| 🎰 **Coin Flip Game** | Choose heads or tails, place your bet, and flip! 50/50 odds. |
| 🆓 **Free Tokens** | Every player gets 1,000 free virtual tokens on registration. No real money. |
| 🏆 **Live Leaderboard** | Sorted by balance — compete to be #1. |
| ⚡ **Recent Flips** | See the latest flips from all players in real-time. |
| 📊 **Player Stats** | Track wins, losses, win rate, current streak, best streak, biggest win. |
| 🎨 **Casino UI** | Premium dark theme with coin animations, sparkle effects, and smooth interactions. |

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Smart Contract | Solidity 0.8.20 |
| Testing | Foundry |
| Frontend | Vanilla HTML, CSS, JavaScript |
| Wallet | MetaMask / any EVM wallet |
| Hosting | Vercel |

---

## 📂 Project Structure

```
coinflip-casino/
├── contracts/
│   ├── CoinFlipCasino.sol       # Core game contract
│   └── CoinFlipCasino.t.sol     # Foundry test suite
├── frontend/
│   ├── index.html               # Game UI (register + game screens)
│   └── style.css                # Casino-themed design system
├── ignition/
│   └── modules/
│       └── CoinFlipCasino.ts    # Hardhat Ignition deployment
└── test/
    └── CoinFlipCasino.ts        # Mocha/Chai tests
```

---

## 🚀 Getting Started

### Prerequisites

- [Node.js](https://nodejs.org/) v18+
- [MetaMask](https://metamask.io/) browser extension

### Run Tests

```bash
forge test -vvv
```

### Deploy Locally

```bash
# Start local node
npx hardhat node

# Deploy
npx hardhat ignition deploy ./ignition/modules/CoinFlipCasino.ts --network localhost
```

### Run Frontend

```bash
cd frontend
python3 -m http.server 5500
# Open http://localhost:5500
```

---

## 🎮 How to Play

1. **Connect** your MetaMask wallet
2. **Register** with a username (1–20 characters)
3. **Choose** Heads or Tails
4. **Set** your bet amount (minimum 1 token)
5. **Flip!** — Win = double your bet, Lose = lose your bet
6. **Climb** the leaderboard!

---

## 📋 Smart Contract

The `CoinFlipCasino.sol` contract provides:

- `register()` — Register with a username, receive 1,000 free tokens
- `flip()` — Place a bet and flip the coin
- `changeName()` — Update your display name
- `getPlayer()` — Get full player stats
- `getLeaderboard()` — Sorted leaderboard of all players
- `getRecentFlips()` — Recent flip history

---

## 📜 License

MIT

---

Built with ❤️ on Ethereum
