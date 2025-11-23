// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ChaosHook} from "../../contracts/ChaosHook.sol";

contract MockEntropy {
    address public consumer;

    function setConsumer(address _consumer) public {
        consumer = _consumer;
    }

    function getFeeV2() public pure returns (uint128) {
        return 1e15;
    }

    function requestV2() external payable returns (uint64) {
        require(msg.value >= getFeeV2(), "fee");
        return uint64(block.number); // Use block.number as sequence
    }
}
