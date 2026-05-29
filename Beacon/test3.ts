import hre from "hardhat";
async function main() {
  const result = await hre.network.create();
  console.log("Keys in result:", Object.keys(result));
}
main();
