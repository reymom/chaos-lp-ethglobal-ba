// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IPoolManager} from "v4-core/src/interfaces/IPoolManager.sol";
import {
    ModifyLiquidityParams,
    SwapParams
} from "v4-core/src/types/PoolOperation.sol";
import {PoolKey} from "v4-core/src/types/PoolKey.sol";
import {BalanceDelta} from "v4-core/src/types/BalanceDelta.sol";
import {Currency} from "v4-core/src/types/Currency.sol";

contract MockPoolManager is IPoolManager {
    int24 public lastTickLower;
    int24 public lastTickUpper;
    int256 public lastLiquidityDelta;

    function modifyLiquidity(
        PoolKey memory,
        ModifyLiquidityParams memory params,
        bytes calldata
    )
        external
        override
        returns (BalanceDelta callerDelta, BalanceDelta feesAccrued)
    {
        lastTickLower = params.tickLower;
        lastTickUpper = params.tickUpper;
        lastLiquidityDelta = params.liquidityDelta;
        return (BalanceDelta.wrap(0), BalanceDelta.wrap(0));
    }

    function initialize(
        PoolKey memory,
        uint160
    ) external override returns (int24) {
        revert("MockPoolManager: not implemented");
    }

    function swap(
        PoolKey memory,
        SwapParams memory,
        bytes calldata
    ) external override returns (BalanceDelta) {
        revert("MockPoolManager: not implemented");
    }

    function donate(
        PoolKey memory,
        uint256,
        uint256,
        bytes calldata
    ) external override returns (BalanceDelta) {
        revert("MockPoolManager: not implemented");
    }

    function unlock(bytes calldata) external override returns (bytes memory) {
        revert("MockPoolManager: not implemented");
    }

    function sync(Currency) external override {
        revert("MockPoolManager: not implemented");
    }

    function take(Currency, address, uint256) external override {
        revert("MockPoolManager: not implemented");
    }

    function settle() external payable override returns (uint256) {
        revert("MockPoolManager: not implemented");
    }

    function settleFor(address) external payable override returns (uint256) {
        revert("MockPoolManager: not implemented");
    }

    function clear(Currency, uint256) external override {
        revert("MockPoolManager: not implemented");
    }

    function mint(address, uint256, uint256) external override {
        revert("MockPoolManager: not implemented");
    }

    function burn(address, uint256, uint256) external override {
        revert("MockPoolManager: not implemented");
    }

    function updateDynamicLPFee(PoolKey memory, uint24) external override {
        revert("MockPoolManager: not implemented");
    }

    function balanceOf(
        address,
        uint256
    ) external view override returns (uint256) {
        return 0;
    }

    function allowance(
        address,
        address,
        uint256
    ) external view override returns (uint256) {
        return 0;
    }

    function approve(
        address,
        uint256,
        uint256
    ) external override returns (bool) {
        revert("MockPoolManager: not implemented");
    }

    function isOperator(
        address,
        address
    ) external view override returns (bool) {
        return false;
    }

    function setOperator(address, bool) external override returns (bool) {
        revert("MockPoolManager: not implemented");
    }

    function transfer(
        address,
        uint256,
        uint256
    ) external override returns (bool) {
        revert("MockPoolManager: not implemented");
    }

    function transferFrom(
        address,
        address,
        uint256,
        uint256
    ) external override returns (bool) {
        revert("MockPoolManager: not implemented");
    }

    function extsload(bytes32) external view override returns (bytes32) {
        revert("MockPoolManager: not implemented");
    }

    function extsload(
        bytes32[] calldata
    ) external view override returns (bytes32[] memory) {
        revert("MockPoolManager: not implemented");
    }

    function extsload(
        bytes32,
        uint256
    ) external view override returns (bytes32[] memory) {
        revert("MockPoolManager: not implemented");
    }

    function exttload(bytes32) external view override returns (bytes32) {
        revert("MockPoolManager: not implemented");
    }

    function exttload(
        bytes32[] calldata
    ) external view override returns (bytes32[] memory) {
        revert("MockPoolManager: not implemented");
    }

    function collectProtocolFees(
        address,
        Currency,
        uint256
    ) external override returns (uint256) {
        revert("MockPoolManager: not implemented");
    }

    function protocolFeeController() external view override returns (address) {
        return address(0);
    }

    function protocolFeesAccrued(
        Currency
    ) external view override returns (uint256) {
        return 0;
    }

    function setProtocolFee(PoolKey memory, uint24) external override {
        revert("MockPoolManager: not implemented");
    }

    function setProtocolFeeController(address) external override {
        revert("MockPoolManager: not implemented");
    }

    function getSlot0(
        bytes32
    ) external pure returns (uint160, int24, uint16, uint16) {
        revert("MockPoolManager: not implemented");
    }
}
