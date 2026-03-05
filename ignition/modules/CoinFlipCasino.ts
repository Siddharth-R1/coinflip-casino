import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("CoinFlipCasinoModule", (m) => {
    const casino = m.contract("CoinFlipCasino");
    return { casino };
});
