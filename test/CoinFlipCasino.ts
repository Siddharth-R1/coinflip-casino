import { expect } from "chai";
import { network } from "hardhat";

const { ethers } = await network.connect();

describe("CoinFlipCasino", function () {
    it("Should let a player register", async function () {
        const casino = await ethers.deployContract("CoinFlipCasino");
        const [, player] = await ethers.getSigners();

        await casino.connect(player).register("TestPlayer");

        const info = await casino.getPlayer(player.address);
        expect(info.name).to.equal("TestPlayer");
        expect(info.balance).to.equal(ethers.parseEther("1000"));
        expect(info.registered).to.be.true;
    });

    it("Should prevent double registration", async function () {
        const casino = await ethers.deployContract("CoinFlipCasino");
        const [, player] = await ethers.getSigners();

        await casino.connect(player).register("Player1");
        await expect(casino.connect(player).register("Player2"))
            .to.be.revertedWith("Already registered");
    });

    it("Should let a player flip and update stats", async function () {
        const casino = await ethers.deployContract("CoinFlipCasino");
        const [, player] = await ethers.getSigners();

        await casino.connect(player).register("Flipper");
        await casino.connect(player).flip(true, ethers.parseEther("10"));

        const info = await casino.getPlayer(player.address);
        const totalGames = info.wins + info.losses;
        expect(totalGames).to.equal(1n);
        expect(await casino.totalFlips()).to.equal(1n);
    });

    it("Should emit CoinFlipped event", async function () {
        const casino = await ethers.deployContract("CoinFlipCasino");
        const [, player] = await ethers.getSigners();

        await casino.connect(player).register("EventTester");
        await expect(casino.connect(player).flip(true, ethers.parseEther("5")))
            .to.emit(casino, "CoinFlipped");
    });

    it("Should return leaderboard", async function () {
        const casino = await ethers.deployContract("CoinFlipCasino");
        const [, p1, p2] = await ethers.getSigners();

        await casino.connect(p1).register("Alice");
        await casino.connect(p2).register("Bob");

        const [addrs, names, balances] = await casino.getLeaderboard();
        expect(addrs.length).to.equal(2);
        expect(names[0]).to.be.a("string");
        expect(balances[0]).to.equal(ethers.parseEther("1000"));
    });
});
