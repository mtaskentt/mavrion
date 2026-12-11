module.exports = {
  compilers: {
    solc: {
      version: "0.8.31",
      settings: {
        optimizer: {
          enabled: true,
          runs: 200
        },
        evmVersion: "istanbul"
      }
    }
  }
};
