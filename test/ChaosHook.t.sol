// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import {TickMath} from "v4-core/src/libraries/TickMath.sol";
import {Hooks} from "v4-core/src/libraries/Hooks.sol";
import {IHooks} from "v4-core/src/interfaces/IHooks.sol";
import {IPoolManager} from "v4-core/src/interfaces/IPoolManager.sol";
import {PoolKey} from "v4-core/src/types/PoolKey.sol";
import {PoolIdLibrary} from "v4-core/src/types/PoolId.sol";
import {Currency} from "v4-core/src/types/Currency.sol";
import {HookMiner} from "v4-periphery/src/utils/HookMiner.sol";

import {ChaosHook} from "../contracts/ChaosHook.sol";
import {MockPyth} from "./mocks/MockPyth.sol";
import {MockEntropy} from "./mocks/MockEntropy.sol";
import {MockPoolManager} from "./mocks/MockPoolManager.sol";

contract ChaosHookTest is Test {
    using PoolIdLibrary for PoolKey;

    ChaosHook public chaos;
    MockPyth public mockPyth;
    MockEntropy public mockEntropy;
    MockPoolManager public mockPoolManager;

    address alice = address(0xAAA1);

    // For tests we can just use a dummy bytes32; for live we'll plug Base ETH/USD.
    bytes32 constant ETHUSD_FEED_ID = bytes32(uint256(0x1234));

    function setUp() public {
        mockPyth = new MockPyth();
        mockEntropy = new MockEntropy();
        mockPoolManager = new MockPoolManager();

        uint160 flags = uint160(Hooks.BEFORE_ADD_LIQUIDITY_FLAG);
        bytes memory constructorArgs = abi.encode(
            IPoolManager(address(mockPoolManager)),
            address(mockEntropy),
            address(mockPyth),
            ETHUSD_FEED_ID
        );
        (address chaosAddress, bytes32 salt) = HookMiner.find(
            address(this),
            flags,
            type(ChaosHook).creationCode,
            constructorArgs
        );

        chaos = new ChaosHook{salt: salt}(
            IPoolManager(address(mockPoolManager)),
            address(mockEntropy),
            address(mockPyth),
            ETHUSD_FEED_ID
        );

        // Sanity-check: deployed address must match what HookMiner predicted
        require(
            address(chaos) == chaosAddress,
            "ChaosHookTest: hook address mismatch"
        );

        // Wire mock entropy so it can call back into the hook
        mockEntropy.setConsumer(address(chaos));
    }

    function testPriceToTick_NormalizedPrices() public {
        // 2000 * 1e8, expo = -8
        mockPyth.setPrice(ETHUSD_FEED_ID, 2000 * 1e8, -8);
        int24 tick = chaos.getLatestTick();
        assertGt(tick, TickMath.MIN_TICK);
        assertLt(tick, TickMath.MAX_TICK);
    }

    function testPriceToTick_ExtremeLowPrice() public {
        // 1 * 1e8 with expo -8 => normalizedPrice = 1
        mockPyth.setPrice(ETHUSD_FEED_ID, 1 * 1e8, -8);
        int24 tick = chaos.getLatestTick();
        assertGt(tick, TickMath.MIN_TICK);
    }

    function testPriceToTick_ExtremeHighPrice() public {
        mockPyth.setPrice(ETHUSD_FEED_ID, 500_000 * 1e8, -8);
        int24 tick = chaos.getLatestTick();
        assertLt(tick, TickMath.MAX_TICK);
    }

    function test_RevertWhenOraclePriceIsZero() public {
        mockPyth.setPrice(ETHUSD_FEED_ID, 0, -8);
        vm.expectRevert("ChaosHook: invalid oracle price");
        chaos.getLatestTick();
    }

    function testEntropyCallbackRangesSnapAndClamp() public {
        mockPyth.setPrice(ETHUSD_FEED_ID, 2500 * 1e8, -8);
        PoolKey memory key = PoolKey({
            currency0: Currency.wrap(address(0xAAA1)), // arbitrary, but non-zero pair
            currency1: Currency.wrap(address(0xAAA2)),
            fee: 3000, // 0.3% typical
            tickSpacing: 10,
            hooks: IHooks(address(chaos)) // or address(0)
        });
        // fill other PoolKey fields as needed
        // Simulate request: pendingRequests[sequence] = key.toId();
        chaos._setPendingRequestForTest(42, key);
        // Use random number that gives edge-case range
        bytes32 rand = bytes32(uint256(2 ** 255)); // bias sign and offset

        // chaos.entropyCallback(42, address(mockEntropy), rand);
        vm.prank(address(mockEntropy));
        chaos.testEntropyCallback(42, address(mockEntropy), rand);

        // Check the poolManager got properly clamped ticks
        int24 lower = mockPoolManager.lastTickLower();
        int24 upper = mockPoolManager.lastTickUpper();
        int24 spacing = 10;
        // Should snap exactly to tickSpacing and clamp
        assertEq(lower % spacing, 0, "tickLower not snapped to spacing");
        assertEq(upper % spacing, 0, "tickUpper not snapped to spacing");
        assertGt(lower, TickMath.MIN_TICK, "lower below min");
        assertLt(upper, TickMath.MAX_TICK, "upper above max");
        assertLt(lower, upper, "lower not less than upper");
    }

    function testMultipleRequestsOutstanding() public {
        mockPyth.setPrice(ETHUSD_FEED_ID, 1700 * 1e8, -8);
        PoolKey memory key = PoolKey({
            currency0: Currency.wrap(address(0xAAA1)),
            currency1: Currency.wrap(address(0xAAA2)),
            fee: 3000,
            tickSpacing: 10,
            hooks: IHooks(address(chaos))
        });
        for (uint64 i = 0; i < 5; ++i) {
            chaos._setPendingRequestForTest(i, key);
        }
        // Fulfill in random order
        for (int64 j = 4; j >= 0; --j) {
            vm.prank(address(mockEntropy));
            chaos.testEntropyCallback(
                uint64(j),
                address(mockEntropy),
                keccak256(abi.encodePacked(j))
            );
        }
        for (uint64 k = 0; k < 5; ++k) {
            assertEq(
                chaos.getPendingTickSpacing(k),
                0,
                "pendingRequests not cleared"
            );
        }
    }
}
