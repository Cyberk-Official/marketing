// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import "forge-std/Test.sol";
import "forge-std/console.sol";

import "../vault-modular/BaseTestModular.sol";
import "../../src/libraries/PositionLib.sol";
import "../../src/governance/MultisigWallet.sol";

// ========================================================================
// [H-01] staticcall view routing breaks funding reads
// ========================================================================

contract PoC_H01_StaticCallBreaksFunding is BaseTestModular {
    // EIP-7201 slots
    bytes32 internal constant FUNDING_SLOT = keccak256(
        abi.encode(uint256(keccak256(bytes("boolean.vault.funding"))) - 1)
    ) & ~bytes32(uint256(0xff));

    function setUp() public override {
        super.setUp();
    }

    /**
     * @notice PoC: staticcall reads module's empty storage, not router's
     *
     * VaultRouter._staticDelegate() uses module.staticcall(data).
     * staticcall executes in the MODULE's storage context (empty),
     * NOT the router proxy's storage (where actual data lives).
     *
     * This test proves:
     * 1. Funding data EXISTS in router storage (verified by direct reads)
     * 2. calculatePositionFunding() returns 0 (broken by staticcall)
     * 3. Therefore funding is NEVER charged during settlement
     */
    function test_H01_StaticCallReturnsBrokenFundingData() public {
        // ================================================================
        // Step 1: Set up vault with funding enabled + exposure
        // ================================================================
        _addLiquidity(liquidityProvider, 100_000 ether);

        // Enable funding via VaultManager (delegatecall path - writes to router storage correctly)
        vm.prank(address(vaultManager));
        vault.setFundingEnabled(true);

        // Set exposure and cumulative rates directly in router proxy storage
        // FundingStorage layout: [cumLong, cumShort, lastTime, lastHour, longOI, shortOI, config, enabled]
        int256 cumulativeLongRate = 1e15;   // Longs have accumulated 0.001 of funding debt
        int256 cumulativeShortRate = -1e15; // Shorts have accumulated 0.001 of funding credit

        vm.store(testVault, bytes32(uint256(FUNDING_SLOT) + 0), bytes32(uint256(cumulativeLongRate)));
        vm.store(testVault, bytes32(uint256(FUNDING_SLOT) + 1), bytes32(uint256(uint256(int256(cumulativeShortRate)))));
        vm.store(testVault, bytes32(uint256(FUNDING_SLOT) + 4), bytes32(uint256(100_000 ether))); // longOI
        vm.store(testVault, bytes32(uint256(FUNDING_SLOT) + 5), bytes32(uint256(50_000 ether)));  // shortOI

        // ================================================================
        // Step 2: Verify data EXISTS in router storage (direct reads work)
        // ================================================================
        // VaultRouter's direct storage accessors read from proxy storage correctly
        assertEq(vault.cumulativeFundingRateLong(), cumulativeLongRate, "Direct read: cumLong");
        assertEq(vault.cumulativeFundingRateShort(), cumulativeShortRate, "Direct read: cumShort");
        assertEq(vault.totalLongExposure(), 100_000 ether, "Direct read: longOI");
        assertEq(vault.totalShortExposure(), 50_000 ether, "Direct read: shortOI");
        assertTrue(vault.fundingEnabled(), "Direct read: funding enabled");

        console.log("[H-01] Router proxy storage (direct reads):");
        console.log("  fundingEnabled:  true");
        console.log("  cumLongRate:     %s", uint256(cumulativeLongRate));
        console.log("  cumShortRate:    -%s", uint256(-cumulativeShortRate));
        console.log("  totalLongOI:     %s", vault.totalLongExposure() / 1e18);
        console.log("  totalShortOI:    %s", vault.totalShortExposure() / 1e18);

        // ================================================================
        // Step 3: Call calculatePositionFunding via VaultRouter
        //         This uses _staticDelegateToFunding() → module.staticcall()
        //         The module reads its OWN empty storage!
        // ================================================================
        uint256 positionSize = 10_000 ether;
        int256 fundingOwed = vault.calculatePositionFunding(
            0,              // entryRateLong (position opened at rate 0)
            0,              // entryRateShort
            positionSize,   // 10,000 token position
            1               // LONG direction
        );

        console.log("");
        console.log("[H-01] calculatePositionFunding() via VaultRouter (staticcall):");
        console.log("  Result: %s", uint256(fundingOwed));
        console.log("");

        // ================================================================
        // BUG: Funding should be > 0, but staticcall reads module's empty storage
        //      where fundingEnabled = false → returns 0 immediately
        // ================================================================
        assertEq(fundingOwed, 0, "BUG: staticcall returns 0 - funding completely broken");

        // Also verify getCurrentHourlyFundingRate is broken
        (uint256 rateBps, bool longsPayShorts, uint256 imbalanceBps, bool hasCounterparty) =
            vault.getCurrentHourlyFundingRate();
        assertEq(rateBps, 0, "BUG: hourly rate returns 0");
        assertFalse(hasCounterparty, "BUG: reports no counterparty despite 150K OI");

        // Also verify checkFundingLiquidation is broken
        (bool isLiquidatable,,) = vault.checkFundingLiquidation(
            1 ether, 0, 0, 100 ether, 1, 8000
        );
        assertFalse(isLiquidatable, "BUG: funding liquidation always returns false");

        console.log("========================================");
        console.log("  IMPACT:");
        console.log("  - Funding is NEVER charged during settlement");
        console.log("  - Funding-based liquidations are DISABLED");
        console.log("  - All funding rate views return ZERO");
        console.log("");
        console.log("  ROOT CAUSE: VaultRouter._staticDelegate() uses");
        console.log("  module.staticcall() which reads MODULE storage");
        console.log("  (empty), not ROUTER proxy storage (has data)");
        console.log("========================================");
    }
}

// ========================================================================
// [H-02] Pending-close processing ignores slippage and deadline
// ========================================================================

contract PoC_H02_PendingCloseIgnoresSlippageDeadline is BaseTestModular {
    function setUp() public override {
        super.setUp();
        // Graduate vault with liquidity
        _addLiquidity(liquidityProvider, DEFAULT_GRADUATION_THRESHOLD);
    }

    /**
     * @notice PoC: Position closed at the exact price user rejected, past deadline
     *
     * Flow:
     * 1. User opens LONG at price 100
     * 2. Price drops to 90 - user wants minimum 95 (maxAcceptablePrice)
     * 3. closePosition() rejects price → moves to PENDING_CLOSE with closePrice=90
     * 4. 24 hours pass (far past user's 30-minute deadline)
     * 5. Keeper processes pending close → settles at 90 (the REJECTED price!)
     * 6. Neither deadline nor maxAcceptablePrice are re-checked
     */
    function test_H02_SettlesAtRejectedPricePastDeadline() public {
        // ================================================================
        // Step 1: Open a LONG position at price 100
        // ================================================================
        uint256 openPrice = 100e18;
        uint256 collateral = 1 ether;
        uint8 leverage = 2;
        uint8 direction = 1; // LONG

        mockRegistry.setPrice(address(projectToken), address(usdc), int256(openPrice));
        mockAdapter.setMockTimestamp(block.timestamp);

        vm.startPrank(user1);
        projectToken.approve(address(positionManager), collateral);
        uint64 positionId = positionManager.openPosition(
            address(projectToken),
            collateral,
            leverage,
            direction,
            openPrice + 10e18, // maxAcceptablePrice for open (lenient)
            block.timestamp + 1 hours,
            ""
        );
        vm.stopPrank();

        // Verify position is OPEN
        PositionLib.Position memory pos = positionManager.getPosition(positionId);
        assertEq(pos.state, PositionLib.POSITION_STATE_OPEN, "Position should be OPEN");
        console.log("[H-02] Step 1: LONG position opened at price 100");
        console.log("  positionId:", positionId);

        // ================================================================
        // Step 2: Warp past minHoldTime, drop price to 90
        // ================================================================
        vm.warp(block.timestamp + 120); // 2 minutes > minPositionHoldTime (60s)

        uint256 badPrice = 90e18; // Bad for LONG (price dropped)
        mockRegistry.setPrice(address(projectToken), address(usdc), int256(badPrice));
        mockAdapter.setMockTimestamp(block.timestamp);

        // ================================================================
        // Step 3: User closes with maxAcceptablePrice = 95
        //         Price 90 < 95 → NOT acceptable for LONG → PENDING_CLOSE
        // ================================================================
        uint256 userDeadline = block.timestamp + 30 minutes;
        uint256 userMaxAcceptable = 95e18; // User wants at least 95

        vm.prank(user1);
        positionManager.closePosition(
            positionId,
            userDeadline,
            userMaxAcceptable,
            ""
        );

        // Verify position is PENDING_CLOSE
        pos = positionManager.getPosition(positionId);
        assertEq(
            pos.state,
            PositionLib.POSITION_STATE_PENDING_CLOSE,
            "Position should be PENDING_CLOSE"
        );
        assertTrue(positionManager.hasPendingCloseRequest(positionId), "Should have pending request");

        // Verify the saved price is the REJECTED price
        PositionManager.PendingCloseRequest memory req =
            positionManager.getPendingCloseRequest(positionId);
        assertEq(req.closePrice, badPrice, "Saved price is the rejected 90");
        assertEq(req.deadline, userDeadline, "Saved deadline");
        assertEq(req.maxAcceptablePrice, userMaxAcceptable, "Saved maxAcceptable");

        console.log("[H-02] Step 3: Price 90 < maxAcceptable 95 -> PENDING_CLOSE");
        console.log("  Saved closePrice:", req.closePrice / 1e18);
        console.log("  Saved deadline:", req.deadline);
        console.log("  Saved maxAcceptable:", req.maxAcceptablePrice / 1e18);

        // ================================================================
        // Step 4: Warp 24 HOURS past deadline
        // ================================================================
        uint256 savedDeadline = req.deadline; // 1921
        uint256 futureTime = savedDeadline + 24 hours;
        vm.warp(futureTime);
        mockAdapter.setMockTimestamp(futureTime); // Keep oracle fresh

        assertTrue(block.timestamp > savedDeadline, "We are past user's deadline");
        console.log("[H-02] Step 4: Warped 24 hours past deadline");
        console.log("  Current time:", block.timestamp);
        console.log("  User deadline:", savedDeadline);
        console.log("  Time past deadline:", (block.timestamp - savedDeadline) / 3600, "hours");

        // ================================================================
        // Step 5: Keeper processes pending close
        //         BUG: No deadline check, no price re-validation
        //         Settles at the REJECTED price of 90
        // ================================================================
        vm.prank(admin);
        positionManager.processPendingClosePositions(10);

        // Verify position was CLOSED
        pos = positionManager.getPosition(positionId);
        assertTrue(
            pos.state != PositionLib.POSITION_STATE_PENDING_CLOSE,
            "Position should no longer be PENDING_CLOSE"
        );

        // The position was settled at price 90 - the price user rejected!
        assertEq(pos.closePrice, badPrice, "BUG: Settled at the REJECTED price");

        console.log("[H-02] Step 5: Keeper processed pending close");
        console.log("  Close price used:", pos.closePrice / 1e18);
        console.log("");
        console.log("========================================");
        console.log("  BUGS DEMONSTRATED:");
        console.log("  1. Settled at price 90 - the price user REJECTED");
        console.log("     (user wanted minimum 95 for LONG)");
        console.log("  2. Settled 24 HOURS after user's deadline");
        console.log("     (deadline was never re-checked)");
        console.log("  3. _isPriceAcceptable() was NEVER called");
        console.log("========================================");
    }
}

// ========================================================================
// [H-03] LP rewards lost after withdrawal (previously H-01)
// ========================================================================

contract PoC_H03_LPRewardsLostAfterWithdrawal is BaseTestModular {
    bytes32 internal constant REWARDS_SLOT = keccak256(
        abi.encode(uint256(keccak256(bytes("boolean.vault.rewards"))) - 1)
    ) & ~bytes32(uint256(0xff));

    function setUp() public override {
        super.setUp();
    }

    /**
     * @notice LP deposits, earns rewards, withdraws liquidity, cannot claim
     */
    function test_H03_LPCannotClaimAfterWithdrawal() public {
        uint256 depositAmount = 10_000 ether;
        uint256 rewardAmount = 500 ether;

        // Step 1: LP deposits
        _addLiquidity(user1, depositAmount);
        VaultStorageLib.LPPosition memory lpPos = vault.getLPPosition(user1);
        assertTrue(lpPos.shares > 0, "LP should have shares");
        console.log("[H-03] Step 1: LP deposited %s tokens, shares: %s", depositAmount / 1e18, lpPos.shares);

        // Step 2: Set claimable rewards (simulates finalizeDailyReward outcome)
        uint256 mappingBaseSlot = uint256(REWARDS_SLOT) + 5;
        vm.store(testVault, keccak256(abi.encode(user1, mappingBaseSlot)), bytes32(rewardAmount));
        projectToken.mint(testVault, rewardAmount);

        uint256 claimable = vault.getClaimableRewards(user1);
        assertEq(claimable, rewardAmount, "Rewards should exist");
        console.log("[H-03] Step 2: Claimable rewards: %s tokens", claimable / 1e18);

        // Step 3: LP removes liquidity
        vm.prank(user1);
        vault.removeLiquidity();
        lpPos = vault.getLPPosition(user1);
        assertEq(lpPos.shares, 0, "Shares should be 0");
        assertEq(lpPos.user, user1, "User address preserved");
        console.log("[H-03] Step 3: Withdrew. Shares=0, user still set");

        // Step 4: Claim fails!
        vm.prank(user1);
        vm.expectRevert(VaultRewards.NoRewardsToClaim.selector);
        vault.claimRewards();

        // Step 5: Rewards permanently locked
        assertEq(vault.getClaimableRewards(user1), rewardAmount, "Rewards locked forever");
        console.log("[H-03] RESULT: %s tokens PERMANENTLY LOCKED", rewardAmount / 1e18);
    }

    /**
     * @notice Order matters: claim-then-withdraw OK, withdraw-then-claim BROKEN
     */
    function test_H03_OrderOfOperationsMatters() public {
        _addLiquidity(user1, 5_000 ether);
        _addLiquidity(user2, 5_000 ether);

        uint256 mappingBaseSlot = uint256(REWARDS_SLOT) + 5;
        vm.store(testVault, keccak256(abi.encode(user1, mappingBaseSlot)), bytes32(uint256(300 ether)));
        vm.store(testVault, keccak256(abi.encode(user2, mappingBaseSlot)), bytes32(uint256(200 ether)));
        projectToken.mint(testVault, 500 ether);

        // User1: claim THEN withdraw → OK
        vm.prank(user1);
        vault.claimRewards();
        console.log("[H-03] User1 claimed before withdraw: SUCCESS");

        // User2: withdraw THEN claim → LOCKED
        vm.prank(user2);
        vault.removeLiquidity();
        vm.prank(user2);
        vm.expectRevert(VaultRewards.NoRewardsToClaim.selector);
        vault.claimRewards();
        console.log("[H-03] User2 withdrew then claimed: REVERTED - %s tokens locked", vault.getClaimableRewards(user2) / 1e18);
    }
}

// NOTE: BLN-11 (Funding amplification) and BLN-12 (Module initialize unguarded)
// are Informational findings with no real security impact.
// They are documented in the report without PoCs per audit policy:
// - BLN-11: Intended zero-sum design behavior, not a coding bug
// - BLN-12: Implementation hygiene only, does not affect active vaults

// ========================================================================
// [BLN-04] Payout queue blocks module swaps (stale array length)
// ========================================================================

contract PoC_BLN04_PayoutQueueBlocksModuleSwap is BaseTestModular {
    bytes32 internal constant CORE_SLOT = keccak256(
        abi.encode(uint256(keccak256(bytes("boolean.vault.core"))) - 1)
    ) & ~bytes32(uint256(0xff));

    function setUp() public override {
        super.setUp();
        _addLiquidity(liquidityProvider, DEFAULT_GRADUATION_THRESHOLD);
    }

    /**
     * @notice PoC: updateModule checks raw pendingPayoutQueue.length (includes
     *         processed entries) instead of active count (length - queueStartIndex).
     *
     *         We simulate the post-processing state: queue has entries but they are
     *         all already processed (queueStartIndex == length). updateModule still
     *         reverts with PendingOperationsExist.
     */
    function test_BLN04_StaleQueueBlocksModuleUpgrade() public {
        // Step 1: Verify module upgrade works when queue is empty
        VaultCore newCoreModule = new VaultCore();

        // Caller must be vaultManager (core.vaultManager) for authorization
        vm.prank(address(vaultManager));
        vault.updateModule(bytes4(keccak256("MODULE_CORE")), address(newCoreModule));
        console.log("[BLN-04] Step 1: Module upgrade with empty queue: SUCCESS");

        // Step 2: Now simulate stale queue state via storage manipulation
        // pendingPayoutQueue is a dynamic array in CoreStorage.
        // After _processPendingPayouts, queueStartIndex advances but the
        // array is never compacted, so .length stays > 0.
        //
        // We write a non-zero array length directly to simulate this.
        // CoreStorage has pendingPayoutQueue as a dynamic array.
        // We need to find its storage slot and set length > 0.

        // Find the pendingPayoutQueue array slot in CoreStorage
        // CoreStorage fields before pendingPayoutQueue:
        //   address projectToken          (0)
        //   address vaultManager           (1)
        //   address positionManager        (2)
        //   address accessController       (3)
        //   VaultInfo vaultInfo            (4..19, ~16 fields)
        //   VaultParams vaultParams        (20..22, 3 fields)
        //   FeeConfig feeConfig            (23, packed)
        //   mapping betCollateral          (24)
        //   mapping positionPayouts        (25)
        //   address[] vaultLPs             (26)
        //   mapping lpPositions            (27)
        //   mapping lpIndex                (28)
        //   bool paused                    (29)
        //   address treasury               (30)
        //   uint256 feePool                (31)
        //   uint256 queueStartIndex        (32)
        //   uint64[] pendingPayoutQueue    (33)
        //   mapping pendingPayoutUsers     (34)
        // Offset 33 = pendingPayoutQueue length slot

        uint256 queueSlot = uint256(CORE_SLOT) + 33;
        uint256 queueStartSlot = uint256(CORE_SLOT) + 32;

        // Set pendingPayoutQueue.length = 1 (stale entry)
        vm.store(testVault, bytes32(queueSlot), bytes32(uint256(1)));
        // Set queueStartIndex = 1 (all entries processed)
        vm.store(testVault, bytes32(queueStartSlot), bytes32(uint256(1)));

        // Also ensure pendingPositions = 0 (no active positions)
        // pendingPositions is inside VaultInfo at offset ~18 from CORE_SLOT + 4
        // We don't need to set this since the check is OR-based

        console.log("[BLN-04] Step 2: Simulated stale queue (length=1, startIndex=1)");
        console.log("  Active queue depth = 0 (all processed)");
        console.log("  But raw .length = 1");

        // Step 3: Try updateModule - should fail with PendingOperationsExist
        VaultCore anotherModule = new VaultCore();

        vm.prank(address(vaultManager));
        vm.expectRevert(
            abi.encodeWithSelector(VaultRouter.PendingOperationsExist.selector, uint256(0), uint256(1))
        );
        vault.updateModule(bytes4(keccak256("MODULE_CORE")), address(anotherModule));

        console.log("[BLN-04] Step 3: updateModule REVERTED with PendingOperationsExist(0, 1)");
        console.log("");
        console.log("========================================");
        console.log("  BUG: updateModule checks raw pendingPayoutQueue.length");
        console.log("  not active depth (length - queueStartIndex).");
        console.log("  Stale queue history permanently blocks module upgrades.");
        console.log("========================================");
    }
}

// ========================================================================
// [BLN-05] Main trading flows bypass circuit breaker
// ========================================================================

contract PoC_BLN05_CircuitBreakerBypassed is BaseTestModular {
    function setUp() public override {
        super.setUp();
        _addLiquidity(liquidityProvider, DEFAULT_GRADUATION_THRESHOLD);

        // Enable circuit breaker with tight threshold
        priceFeedManager.setCircuitBreakerConfig(
            500,  // 5% max deviation
            60,   // 60s window
            true  // enabled
        );
    }

    /**
     * @notice PoC: getPrice() (view) skips circuit breaker, while
     *         getPriceWithFallback() (state-changing) enforces it.
     *         Trading flows use getPrice(), so abnormal prices pass through.
     */
    function test_BLN05_GetPriceSkipsCircuitBreaker() public {
        // Step 1: Set initial price via setPriceFeedConfigWithInit (required for circuit breaker)
        int256 normalPrice = 100e18;
        mockRegistry.setPrice(address(projectToken), address(usdc), normalPrice);
        mockAdapter.setMockTimestamp(block.timestamp);

        // Initialize circuit breaker baseline via setPriceFeedConfigWithInit
        IPriceFeedManager.PriceFeedConfig memory config = IPriceFeedManager.PriceFeedConfig({
            primaryProviderId: priceFeedManager.CHAINLINK_PROVIDER(),
            secondaryProviderId: priceFeedManager.BLOCKSENSE_PROVIDER(),
            primaryFeed: address(mockAdapter),
            secondaryFeed: address(mockAdapter),
            usePullMode: false
        });
        priceFeedManager.setPriceFeedConfigWithInit(
            address(projectToken), config, "", 3600
        );
        console.log("[BLN-05] Step 1: Normal price recorded: 100");

        // Step 2: Price jumps 60% (way beyond 5% circuit breaker threshold)
        int256 abnormalPrice = 160e18;
        mockRegistry.setPrice(address(projectToken), address(usdc), abnormalPrice);
        mockAdapter.setMockTimestamp(block.timestamp);

        // Step 3: getPriceWithFallback SHOULD trip the circuit breaker
        bool cbTripped = false;
        try priceFeedManager.getPriceWithFallback(address(projectToken), 3600) {
            // Should not reach here
        } catch {
            cbTripped = true;
        }
        assertTrue(cbTripped, "Circuit breaker should trip on 60% deviation");
        console.log("[BLN-05] Step 3: getPriceWithFallback correctly REVERTS (CB tripped)");

        // Step 4: getPrice() does NOT check circuit breaker - returns abnormal price
        (uint256 price,) = priceFeedManager.getPrice(address(projectToken), 3600);
        assertEq(price, uint256(abnormalPrice), "getPrice returns abnormal price without CB check");
        console.log("[BLN-05] Step 4: getPrice() returns abnormal price:", price / 1e18);

        // Step 5: This means openPosition/closePosition can use the abnormal price
        // since they call getPrice(), not getPriceWithFallback()
        vm.startPrank(user1);
        projectToken.approve(address(positionManager), 1 ether);

        // Open position at the 60%-deviated price - circuit breaker doesn't protect this
        uint64 posId = positionManager.openPosition(
            address(projectToken), 1 ether, 2, 1,
            200e18, // maxAcceptablePrice (lenient)
            block.timestamp + 1 hours, ""
        );
        vm.stopPrank();

        PositionLib.Position memory pos = positionManager.getPosition(posId);
        assertEq(pos.openPrice, uint256(abnormalPrice), "Position opened at abnormal price");

        console.log("[BLN-05] Step 5: Position opened at price:", pos.openPrice / 1e18);
        console.log("");
        console.log("========================================");
        console.log("  BUG: Circuit breaker threshold is 5%");
        console.log("  Price jumped 60% but openPosition succeeded");
        console.log("  because getPrice() skips circuit breaker");
        console.log("========================================");
    }
}

// ========================================================================
// [BLN-06] Removed multisig owner's confirmations still count
// ========================================================================

contract PoC_BLN06_MultisigStaleConfirmations is Test {
    MultisigWallet public multisig;

    address public owner1 = makeAddr("owner1");
    address public owner2 = makeAddr("owner2");
    address public owner3 = makeAddr("owner3");
    address public target = makeAddr("target");

    function setUp() public {
        address[] memory owners = new address[](3);
        owners[0] = owner1;
        owners[1] = owner2;
        owners[2] = owner3;

        // 2-of-3 multisig
        multisig = new MultisigWallet(owners, 2);

        // Fund multisig
        vm.deal(address(multisig), 10 ether);
    }

    /**
     * @notice PoC: Removed owner's prior confirmation still counts toward threshold
     *
     * Flow:
     * 1. Owner1 submits tx (auto-confirms, count=1)
     * 2. Owner2 confirms (count=2, threshold reached)
     * 3. Owner2 is removed from multisig
     * 4. Tx still has count=2 (includes removed owner2's confirmation)
     * 5. Execute succeeds even though only 1 active owner confirmed
     */
    function test_BLN06_RemovedOwnerConfirmationStillCounts() public {
        // Step 1: Owner1 submits a transaction (auto-confirms)
        vm.prank(owner1);
        uint256 txId = multisig.submitTransaction(target, 1 ether, "");

        (,,,bool executed, uint256 confirmCount) = multisig.transactions(txId);
        assertEq(confirmCount, 1, "Owner1 auto-confirmed");
        console.log("[BLN-06] Step 1: Owner1 submitted tx, confirmations:", confirmCount);

        // Step 2: Owner2 confirms
        vm.prank(owner2);
        multisig.confirmTransaction(txId);

        (,,,, confirmCount) = multisig.transactions(txId);
        assertEq(confirmCount, 2, "Owner1 + Owner2 confirmed");
        console.log("[BLN-06] Step 2: Owner2 confirmed, confirmations:", confirmCount);

        // Step 3: Remove Owner2 from multisig
        // removeOwner must be called by the multisig itself
        bytes memory removeCalldata = abi.encodeWithSelector(
            MultisigWallet.removeOwner.selector, owner2
        );

        // Submit removeOwner tx
        vm.prank(owner1);
        uint256 removeTxId = multisig.submitTransaction(address(multisig), 0, removeCalldata);

        // Owner3 confirms removeOwner tx
        vm.prank(owner3);
        multisig.confirmTransaction(removeTxId);

        // Execute removeOwner
        vm.prank(owner1);
        multisig.executeTransaction(removeTxId);

        // Verify owner2 is removed
        assertFalse(multisig.isOwner(owner2), "Owner2 should be removed");
        console.log("[BLN-06] Step 3: Owner2 removed from multisig");

        // Step 4: Check the ORIGINAL tx still has count=2
        (,,,, confirmCount) = multisig.transactions(txId);
        assertEq(confirmCount, 2, "BUG: Removed owner's confirmation still counted");
        console.log("[BLN-06] Step 4: Original tx still has confirmations:", confirmCount);
        console.log("  Owner2 is no longer an owner but their confirmation persists!");

        // Step 5: Execute the original tx - it should fail because only 1 active owner
        // confirmed, but it succeeds because confirmationCount was never updated
        uint256 targetBalanceBefore = target.balance;

        vm.prank(owner1);
        multisig.executeTransaction(txId);

        uint256 targetBalanceAfter = target.balance;
        assertEq(targetBalanceAfter - targetBalanceBefore, 1 ether, "Tx executed with stale confirmations");

        console.log("[BLN-06] Step 5: Tx EXECUTED with stale confirmations!");
        console.log("  Target received:", (targetBalanceAfter - targetBalanceBefore) / 1e18, "ETH");
        console.log("");
        console.log("========================================");
        console.log("  BUG: 2-of-3 multisig, but after removing owner2,");
        console.log("  only 1 active owner (owner1) confirmed the tx.");
        console.log("  Owner2's stale confirmation still counts.");
        console.log("  Effective security: 1-of-2 instead of 2-of-2");
        console.log("========================================");
    }
}
