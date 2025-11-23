// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {PythStructs} from "@pythnetwork/pyth-sdk-solidity/PythStructs.sol";

/// @dev Minimal mock for IPyth.getPrice used by ChaosHook tests.
contract MockPyth {
    mapping(bytes32 => PythStructs.Price) private prices;

    /// @notice Set a mock price with given value and exponent.
    /// @param id Pyth price feed id
    /// @param price Price value in Pyth format (e.g. 2000 * 1e8 for expo -8)
    /// @param expo Exponent, usually -8 for USD feeds
    function setPrice(bytes32 id, int64 price, int32 expo) external {
        prices[id] = PythStructs.Price({
            price: price,
            conf: 0, // ignore confidence in tests
            expo: expo,
            publishTime: uint64(block.timestamp)
        });
    }

    /// @notice Minimal subset of IPyth.getPrice used in ChaosHook.
    function getPrice(
        bytes32 id
    ) external view returns (PythStructs.Price memory) {
        PythStructs.Price memory p = prices[id];
        require(p.publishTime != 0, "MockPyth: price not set");
        return p;
    }

    /// @notice Minimal subset of IPyth: ChaosHook calls getPriceUnsafe.
    function getPriceUnsafe(
        bytes32 id
    ) external view returns (PythStructs.Price memory) {
        PythStructs.Price memory p = prices[id];
        require(p.publishTime != 0, "MockPyth: price not set");
        return p;
    }
}
