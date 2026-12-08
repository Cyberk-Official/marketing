# Cyberk Security Assessment - Boolean Protocol

**Project:** Boolean Protocol  
**Date:** March 24, 2026  
**Version:** 1.0 (Final Revision)  
**Auditor:** CyberK Security Team  
**Scope:** Smart Contract Security Audit

---

# Table of Contents

**[Summary](#summary)**

**[Overview](#overview)**

- Project Summary
- Audit Summary
- Vulnerability Summary
- Audit Scope

**[Findings](#findings)**

- BLN-01 : `staticcall` View Routing Breaks Module Storage Reads and Disables Funding
- BLN-02 : Pending-Close Processing Ignores User Slippage and Deadline Guarantees
- BLN-03 : LPs Cannot Claim Already-Accrued Rewards After Withdrawing Liquidity
- BLN-04 : Pending Payout Queue Can Stay Stuck and Blocks Module Swaps
- BLN-05 : Main Trading Flows Bypass the Circuit Breaker
- BLN-06 : Removed Multisig Owners' Approvals Still Count After Removal
- BLN-07 : Already-Eligible LP Can Game Rewards via Late Top-Up
- BLN-08 : VaultFunding Event Logs Incorrect Capped-Hours Value
- BLN-09 : Dead Native-Token Code Path in `addMargin()`
- BLN-10 : Linear O(n) Scan in `_removePendingCloseRequest()`
- BLN-11 : Funding Amplification Math Dangerous Once BLN-01 Is Fixed
- BLN-12 : Module Implementation `initialize()` Unguarded
- BLN-13 : PythOracle `receive()` Accepts ETH With No Withdrawal Path
- BLN-14 : `PositionLib` Integer Truncation Slightly Favors Protocol
- BLN-15 : `VaultViewerModular` Uses Legacy Non-Zero-Sum Funding
- BLN-16 : `VaultManager.depositFromBet()` Uses Unchecked `transferFrom`

**[Appendix](#appendix)**

**[Disclaimer](#disclaimer)**

**[About](#about)**

---

# Summary

This report has been prepared for Boolean Protocol to discover issues and vulnerabilities in the source code of the Boolean Contracts EVM project as well as any contract dependencies that were not part of an officially recognized library. A comprehensive examination has been performed, utilizing Manual Review, Static Analysis, and Foundry-based Proof-of-Concept testing.

The auditing process pays special attention to the following considerations:

- Testing the smart contracts against both common and uncommon attack vectors.
- Assessing the codebase to ensure compliance with current best practices and industry standards (OWASP Smart Contract Top 10 2025).
- Ensuring contract logic meets the specifications and intentions of the client.
- Cross referencing contract structure and implementation against similar smart contracts produced by industry leaders.
- Thorough line-by-line manual review of the entire codebase.
- Verification of upgrade safety patterns for all UUPS proxy contracts.
- Validation of EIP-7201 namespaced storage layout across modular vault system.

The security assessment resulted in findings that ranged from high to informational. We recommend addressing these findings to ensure a high level of security standards and industry practices. We suggest the following recommendations:

- Fix `staticcall` view routing immediately as it disables the entire funding rate system;
- Re-validate slippage and deadline during pending-close processing;
- Gate LP reward claims on `claimableRewards` balance instead of share balance;
- Add explicit payout queue drain mechanism and repair module-upgrade guards;
- Route all trading flows through circuit-breaker-protected oracle paths.

---

# Overview

## Project Summary

| | |
|---|---|
| **Project Name** | Boolean Protocol |
| **Platform** | EVM (Ethereum Virtual Machine) |
| **Language** | Solidity ^0.8.22 |
| **Codebase** | Private Repository |
| **Commit** | `c88eede0cf576f80cccaedd89b522fe60d9347b3` |

## Audit Summary

| | |
|---|---|
| **Delivery Date** | Mar 19, 2026 |
| **Audit Methodology** | Manual Review, Static Analysis, Foundry PoC Testing |
| **Key Components** | PositionManager, SettlementEngine, PriceFeedManager, Modular Vault System (VaultRouter, VaultCore, VaultFunding, VaultRewards), Oracles (Chainlink, Blocksense, Pyth), Governance (MultisigWallet, VersionedBeacon) |

## Vulnerability Summary

| Vulnerability Level | Total | Pending | Declined | Acknowledged | Partially Resolved | Resolved |
|---|---|---|---|---|---|---|
| High | 2 | 2 | 0 | 0 | 0 | 0 |
| Medium | 4 | 4 | 0 | 0 | 0 | 0 |
| Low | 3 | 3 | 0 | 0 | 0 | 0 |
| Informational | 7 | 7 | 0 | 0 | 0 | 0 |

## Audit Scope

| ID | File | SHA256 Checksum |
|---|---|---|
| PM | PositionManager.sol | `77eee855f2c9aa1e5d43782c6fd5f1489c71a259c4e1f2e8a999828b4f53dcc3` |
| PFM | PriceFeedManager.sol | `4421d4d8f3a1ae348c3720bad3ba8c283866b1f9fe716d6636d3fc09727f7d7b` |
| SE | SettlementEngine.sol | `a476c2ffee88963d911c77c0c951d94ce9ccd128fad98db20a30f0baa4da137d` |
| VM | VaultManager.sol | `c84f3d64ce99701af09135cb739c7a2f6f2bdf4b092a39d67978210325d47029` |
| VR | VaultRouter.sol | `9b5f9a29dad5db3bec5bd47a8a4c8e1aeb070f8a3694dd48136ae7483542b59e` |
| VC | VaultCore.sol | `4654182dba4dbe634a0d121af272bc871ac8ded273d5417043f56f4979343987` |
| VF | VaultFunding.sol | `ea7154dbbf1754bb4314851de89bab4482d6ff32e926cdc33442495cab8bf0e0` |
| VRW | VaultRewards.sol | `22a9bba039c4144b0719e92bb4a36a881a2c295fd5aa135797313a46da4a0be7` |
| VAC | VaultAccessController.sol | `3dad75427142cad6f96c0e8ac84f8ea44bf1295e23069bfa6fc83e2333759e46` |
| VAP | VaultAdminProxy.sol | `fd4e690ca26ccaee018508bec8359569367ef27b5b62210d036a1b9ec1425fda` |
| VMB | VaultModuleBase.sol | `79708cd43cc7a8e151de83d2f0db1b2e166f10e56a8b0f3c84dbd90081e1a593` |
| VSL | VaultStorageLib.sol | `75c74cfcde193c9b1a06b555961474675c14883d11a9bf4d94b59f19eda7c4e3` |
| BO | BlocksenseOracle.sol | `02de933716f050600c0f986b0cd73353da64b95bd80a7ba210cebc9111b4bb3c` |
| CO | ChainlinkOracle.sol | `7bba1f0517aa49dba87de06dfb1dcdf831bbc1512d57348927040a34c89c4e71` |
| PO | PythOracle.sol | `592a6fbbce5143014cd022ac50486d5220a34d592cdbbc88918fcf8e980116a1` |
| MW | MultisigWallet.sol | `97137dfc53b9f8b80a84160d9fb41cf8a3332eb69df9b7fe61f6428535ca40e7` |
| VB | VersionedBeacon.sol | `de652d2daa294c4a3589d8ae90139f08e0152683b8e12e84b1b75a1d8c61060a` |
| PL | PositionLib.sol | `802e2353f219ada735da884efa957933b7264e0175ae90452d798a0cc07667ad` |
| ML | MathLib.sol | `2833876a81525e316547daaa717bb212b5df0959ec6c9a4ef453ed88e05a108c` |
| FRL | FundingRateLib.sol | `8e6aa9b1e55e87acc6883ec29d8688e9d425eac8879dd37612226169bc5b8471` |
| VRL | VaultRiskLib.sol | `094b4850a40707a58b177e00e0dbee60806a19372f4d150d6a8f3e2495fa9337` |
| VLL | VaultLiquidityLib.sol | `308b168f3fdd3de52b7a877ad678de7f557fca9dbe76fd4f5bf418c59a0fc89c` |
| VPL | VaultPayoutLib.sol | `3b72da8df2dd64e68de7a3c266c06ec535a45bc8443278398c1d1de115d52bf7` |
| VCL | VaultConfigLib.sol | `0097ecc2bd08d5286d8ce347a3838598d35e5e8fa0c7973e4152d52cee727ddd` |
| VVM | VaultViewerModular.sol | `3ed91a5633adfdae9dd089a9517103d467aedde023cf67eecdb99d1a30e4d471` |

---

# Findings

**16 Total Issues**

- **High**: 2 (12.50%)
- **Medium**: 4 (25.00%)
- **Low**: 3 (18.75%)
- **Informational**: 7 (43.75%)

| ID | Title | Category | Severity | Status |
|---|---|---|---|---|
| BLN-01 | `staticcall` View Routing Breaks Module Storage Reads and Disables Funding | Logical Issue | High | Pending |
| BLN-02 | Pending-Close Processing Ignores User Slippage and Deadline Guarantees | Logical Issue | High | Pending |
| BLN-03 | LPs Cannot Claim Already-Accrued Rewards After Withdrawing Liquidity | Logical Issue | Medium | Pending |
| BLN-04 | Pending Payout Queue Can Stay Stuck and Blocks Module Swaps | Volatile Code | Medium | Pending |
| BLN-05 | Main Trading Flows Bypass the Circuit Breaker | Volatile Code | Medium | Pending |
| BLN-06 | Removed Multisig Owners' Approvals Still Count After Removal | Logical Issue | Medium | Pending |
| BLN-07 | Already-Eligible LP Can Game Rewards via Late Top-Up | Logical Issue | Low | Pending |
| BLN-08 | VaultFunding Event Logs Incorrect Capped-Hours Value | Logical Issue | Low | Pending |
| BLN-09 | Dead Native-Token Code Path in `addMargin()` | Coding Style | Informational | Pending |
| BLN-10 | Linear O(n) Scan in `_removePendingCloseRequest()` | Gas Optimization | Low | Pending |
| BLN-11 | Funding Amplification Math Dangerous Once BLN-01 Is Fixed | Mathematical Operations | Informational | Pending |
| BLN-12 | Module Implementation `initialize()` Unguarded | Upgrade Safety | Informational | Pending |
| BLN-13 | PythOracle `receive()` Accepts ETH With No Withdrawal Path | Volatile Code | Informational | Pending |
| BLN-14 | `PositionLib` Integer Truncation Slightly Favors Protocol | Mathematical Operations | Informational | Pending |
| BLN-15 | `VaultViewerModular` Uses Legacy Non-Zero-Sum Funding | Coding Style | Informational | Pending |
| BLN-16 | `VaultManager.depositFromBet()` Uses Unchecked `transferFrom` | Coding Style | Informational | Pending |

---

## BLN-01 | `staticcall` View Routing Breaks Module Storage Reads and Disables Funding

| Category | Severity | Location | Status |
|---|---|---|---|
| Logical Issue | High | VaultRouter.sol: 504, 530, 547, 595, 647, 1130; VaultFunding.sol: 176, 205, 245; VaultRewards.sol: 342; PositionManager.sol: 1041, 1336, 1469 | Pending |

### Description

The modular vault system calls module code via `delegatecall` for state-changing functions (correct), but via `staticcall` for view functions (broken). In `VaultRouter._staticDelegate()` at line 1130:

```solidity
(bool success, bytes memory result) = module.staticcall(data);
```

`staticcall` executes the module code in the module's own storage context, not the router proxy's. Since modules are logic-only contracts whose EIP-7201 storage was never initialized, all storage-backed reads return default/zero values. The module code explicitly assumes shared storage via `delegatecall` as stated in `VaultModuleBase.sol:19`.

Functions affected via `_staticDelegateToFunding()`:

- `calculatePositionFunding()` reads `fundingEnabled=false` and returns 0
- `getCurrentHourlyFundingRate()` returns 0
- `checkFundingLiquidation()` returns `isLiquidatable=false`
- `getFundingConfig()` returns zeros

Functions affected via `_staticDelegateToRewards()`:

- `calculatePendingRewards()` returns 0

Live protocol logic depends on these values in `PositionManager._processSettlement()` (line 1041), `checkLiquidationDetailed()` (line 1336), and `getPositionFundingInfo()` (line 1469).

### Recommendation

Do not keep storage-backed module views on plain `staticcall`. Recompute these values directly in `VaultRouter` from `VaultStorageLib`, or move the logic to internal/library helpers that operate on the router's own storage.

### Alleviation

*Pending*

---

## BLN-02 | Pending-Close Processing Ignores User Slippage and Deadline Guarantees

| Category | Severity | Location | Status |
|---|---|---|---|
| Logical Issue | High | PositionManager.sol: 571-596, 807-814, 926-947, 957 | Pending |

### Description

When `closePosition()` determines the oracle price violates the user's `maxAcceptablePrice`, the position moves to `PENDING_CLOSE` with the rejected price and original deadline saved (lines 807-814):

```solidity
pendingCloseRequests[positionId] = PendingCloseRequest({
    positionId: positionId,
    requestTime: block.timestamp,
    deadline: deadline,
    maxAcceptablePrice: maxAcceptablePrice,
    closePrice: closePrice,          // the REJECTED price
    pricePublishTime: pricePublishTime
});
```

Later, `_tryClosePendingPosition()` (lines 926-947) uses that same rejected price directly without any re-validation. The stored `deadline` is never enforced again, and `_isPriceAcceptable()` (line 957) exists but is never called during pending-close execution.

The PoC confirmed a position was settled at price 90 (rejected by a user who specified minimum 95), 24 hours after the user's deadline expired.

### Recommendation

Fetch a fresh oracle price during pending-close processing, re-check both slippage via `_isPriceAcceptable()` and deadline, or cancel expired requests instead of forcing settlement.

### Alleviation

*Pending*

---

## BLN-03 | LPs Cannot Claim Already-Accrued Rewards After Withdrawing Liquidity

| Category | Severity | Location | Status |
|---|---|---|---|
| Logical Issue | Medium | VaultCore.sol: 380-383; VaultRewards.sol: 237-240 | Pending |

### Description

`removeLiquidity()` sets `lpPos.shares = 0` but intentionally preserves `lpPos.user` so the LP can claim pending rewards:

```solidity
// VaultCore.sol:383
// Do NOT reset lpPos.user - user can still claim pending rewards!
lpPos.shares = 0;
```

However, `_claimRewardsInternal()` blocks claims when shares are zero:

```solidity
// VaultRewards.sol:240
if (rewardAmount == 0 || lpPos.shares == 0) revert NoRewardsToClaim();
```

This directly contradicts the withdrawal flow's stated intent. The PoC confirmed already-finalized rewards become permanently locked after full exit.

This is a real fund lock on accrued rewards, but affects only accumulated reward balances, not LP principal or protocol-wide solvency.

### Recommendation

Gate claims on `claimableRewards[msg.sender] > 0` or the persisted `lpPos.user` field instead of current share balance.

### Alleviation

*Pending*

---

## BLN-04 | Pending Payout Queue Can Stay Stuck and Blocks Module Swaps

| Category | Severity | Location | Status |
|---|---|---|---|
| Volatile Code | Medium | VaultCore.sol: 531-538, 569, 1126-1169; VaultRouter.sol: 1054-1058 | Pending |

### Description

When liquidity is insufficient, payouts are queued into `pendingPayoutQueue` (lines 531-538). Queue retry only happens inside `executePayout()` at line 569, and there is no explicit public/admin queue-drain entrypoint. If liquidity is restored by LP deposits or fee accumulation, there is no automatic mechanism to flush the queue outside the normal payout path.

Additionally, `_processPendingPayouts()` advances `queueStartIndex` but does not compact the array (lines 1126-1169). `updateModule()` then blocks upgrades whenever raw `pendingPayoutQueue.length > 0` (lines 1054-1058), so one historical queue event can keep module replacement locked permanently even when all active payouts have been processed.

Note: the queue is not permanently stuck for payments, since another `executePayout()` call can re-trigger processing. The stronger issue is module-swap lockout from stale queue history.

### Recommendation

Add an explicit queue processing function callable by admin/keeper. Base the upgrade guard on active queue depth (`length - queueStartIndex`) rather than total array length, or compact the queue after processing.

### Alleviation

*Pending*

---

## BLN-05 | Main Trading Flows Bypass the Circuit Breaker

| Category | Severity | Location | Status |
|---|---|---|---|
| Volatile Code | Medium | PriceFeedManager.sol: 602-635, 705, 786; PositionManager.sol: 393, 555, 646, 757; SettlementEngine.sol: 369 | Pending |

### Description

`PriceFeedManager.getPrice()` (lines 602-635) is the read-only price path used by major state-changing flows. The circuit breaker is only enforced in `getPriceWithFallback()` (line 705) and `getPriceWithUpdate()` (line 786). Open, close, add-margin, admin-close, and settlement-helper flows all use unchecked `getPrice()` and can consume a fresh but abnormal price without running breaker checks.

Note: flows that use `getPriceWithUpdate()` are protected, so this is not universal across every path.

### Recommendation

Move state-changing flows to a circuit-breaker-checked oracle path, or add equivalent validation before using `getPrice()` results in trading logic.

### Alleviation

*Pending*

---

## BLN-06 | Removed Multisig Owners' Approvals Still Count After Removal

| Category | Severity | Location | Status |
|---|---|---|---|
| Logical Issue | Medium | MultisigWallet.sol: 178-186, 215-224, 263-284 | Pending |

### Description

Confirmations are stored as a running `confirmationCount` (lines 178-186). Execution only checks the cached count against `threshold` (lines 215-224). `removeOwner()` (lines 263-284) does not scrub old confirmations from pending transactions. A removed owner's prior approvals remain counted and can contribute to reaching the execution threshold.

### Recommendation

Recompute active-owner confirmations at execution time, or iterate through pending transactions and revoke confirmations from the removed owner during `removeOwner()`.

### Alleviation

*Pending*

---

## BLN-07 | Already-Eligible LP Can Game Rewards via Late Top-Up

| Category | Severity | Location | Status |
|---|---|---|---|
| Logical Issue | Low | VaultRewards.sol: 108-127; VaultRewardsLib.sol: 77-85; VaultCore.sol: 311-318 | Pending |

### Description

Reward distribution uses current `lpPos.shares` at finalization time (VaultRewards.sol lines 108-127). LP eligibility is checked via `stakedAt` in VaultRewardsLib (lines 77-85), which correctly prevents a brand-new depositor from earning same-day rewards. However, `stakedAt` is set only on first deposit (VaultCore.sol lines 311-315) and preserved on subsequent top-ups (line 318). This means an already-eligible LP can top up their position immediately before `finalizeDailyReward()`, and the new shares inherit the original `stakedAt` timestamp, earning a disproportionate share of that day's profits relative to risk borne.

### Recommendation

If this behavior is undesired, track tranche-level timestamps or use time-weighted average shares for reward calculation. This is a design-level decision rather than a coding bug.

### Alleviation

*Pending*

---

## BLN-08 | VaultFunding Event Logs Incorrect Capped-Hours Value

| Category | Severity | Location | Status |
|---|---|---|---|
| Logical Issue | Low | VaultFunding.sol: 114-137 | Pending |

### Description

`lastFundingUpdateHour` is updated first (lines 114-116), then `FundingUpdateCapped` emits `currentHour - funding.lastFundingUpdateHour` (lines 132-137). Since the storage was already updated, this expression always evaluates to zero. The funding state transition itself is correct; only the event payload is wrong.

### Recommendation

Cache `hoursElapsed` before updating storage, then emit the cached value.

### Alleviation

*Pending*

---

## BLN-09 | Dead Native-Token Code Path in `addMargin()`

| Category | Severity | Location | Status |
|---|---|---|---|
| Coding Style | Informational | PositionManager.sol: 362-365, 445-446, 669-675 | Pending |

### Description

`openPosition()` always stores `pos.tokenAddress = projectToken` (lines 445-446), and `projectToken == address(0)` is rejected during validation (lines 362-365). However, `addMargin()` still contains a native-token branch for `pos.tokenAddress == address(0)` (lines 669-675). This code path is unreachable in the current implementation.

### Recommendation

Remove the native-token path for cleaner code, or explicitly revert for `address(0)`.

### Alleviation

*Pending*

---

## BLN-10 | Linear O(n) Scan in `_removePendingCloseRequest()`

| Category | Severity | Location | Status |
|---|---|---|---|
| Gas Optimization | Low | PositionManager.sol: 845-852 | Pending |

### Description

Removal uses a linear scan plus swap/pop through the `pendingClosePositionIds` array (lines 845-852). Processing is keeper-side (lines 861-882), so the cost is borne by operations infrastructure, not users. With a large number of pending positions, this can become gas-expensive.

### Recommendation

Maintain an index mapping (`positionId` to `arrayIndex`) for O(1) removal.

### Alleviation

*Pending*

---

## BLN-11 | Funding Amplification Math Dangerous Once BLN-01 Is Fixed

| Category | Severity | Location | Status |
|---|---|---|---|
| Mathematical Operations | Informational | FundingRateLib.sol: 253-266, 302-318 | Pending |

### Description

Zero-sum receiver-side funding is amplified by `dominantOI / receiverOI` as explicitly encoded in the library. If the minority side OI is very small, a tiny receiver position can capture nearly all payments from the dominant side. PoC confirmed a 1-token SHORT capturing 100% of funding from 1,000,000 tokens of LONG exposure.

Today this is partially masked by BLN-01 because funding settlement reads are broken. Once BLN-01 is fixed, the formula becomes active.

This is the intended zero-sum funding mechanism, not an accidental coding bug. It is flagged here as an economic-design consideration for the protocol team to evaluate.

### Recommendation

Evaluate whether the current amplification behavior is acceptable for the protocol's economic model. If not, cap the amplification factor or enforce a minimum minority-side OI threshold.

### Alleviation

*Pending*

---

## BLN-12 | Module Implementation `initialize()` Unguarded

| Category | Severity | Location | Status |
|---|---|---|---|
| Upgrade Safety | Informational | VaultCore.sol: 193-270; VaultRouter.sol: 63-66, 81 | Pending |

### Description

`VaultCore.initialize()` is externally callable and unguarded (lines 193-270). The router itself is properly initializer-guarded (VaultRouter lines 63-66, 81). Since live vault state lives in router storage via `delegatecall`, the module implementation's own storage is not used by active vaults. This is not an active router takeover but is inconsistent with the rest of the codebase where all other contracts use `_disableInitializers()` in their constructors.

### Recommendation

Add `_disableInitializers()` constructor protection to module implementations for consistency.

### Alleviation

*Pending*

---

## BLN-13 | PythOracle `receive()` Accepts ETH With No Withdrawal Path

| Category | Severity | Location | Status |
|---|---|---|---|
| Volatile Code | Informational | PythOracle.sol: 271-275, 318-321, 489 | Pending |

### Description

The contract has a payable `receive()` at line 489 and no ETH-withdraw function. Normal overpayment during update flows is already refunded (lines 271-275 and 318-321). Only accidental direct ETH transfers sent outside the normal oracle update path would be stranded.

### Recommendation

Add an owner-only `withdrawETH()` function as a cleanup measure.

### Alleviation

*Pending*

---

## BLN-14 | `PositionLib` Integer Truncation Slightly Favors Protocol

| Category | Severity | Location | Status |
|---|---|---|---|
| Mathematical Operations | Informational | PositionLib.sol: 159 | Pending |

### Description

`priceDeviationBps = liquidationThreshold / leverage` uses integer division which truncates. For leverage=3 and threshold=8000, the result is 2666 bps instead of 2666.67. This is deterministic integer math bias at very small granularity, marginally favoring the protocol by triggering liquidation slightly earlier than theoretical.

### Recommendation

Document this behavior. Not worth prioritizing over logic bugs.

### Alleviation

*Pending*

---

## BLN-15 | `VaultViewerModular` Uses Legacy Non-Zero-Sum Funding

| Category | Severity | Location | Status |
|---|---|---|---|
| Coding Style | Informational | VaultViewerModular.sol: 434-441, 478-485; VaultFunding.sol: 180, 249 | Pending |

### Description

The viewer uses the deprecated `FundingRateLib.calculatePositionFunding()` (lines 434-441 and 478-485), while the vault uses `calculatePositionFundingZeroSum()` (VaultFunding lines 180 and 249). UI and read-side estimates can drift from live vault accounting.

### Recommendation

Update the viewer to use the zero-sum calculation for consistency with live vault behavior.

### Alleviation

*Pending*

---

## BLN-16 | `VaultManager.depositFromBet()` Uses Unchecked `transferFrom`

| Category | Severity | Location | Status |
|---|---|---|---|
| Coding Style | Informational | VaultManager.sol: 349 | Pending |

### Description

`VaultManager.depositFromBet()` transfers collateral using raw `IERC20.transferFrom()` (line 349) without SafeERC20:

```solidity
IERC20(_projectToken).transferFrom(positionManager, vaultAddress, amount);
```

The return value is not checked. For ERC20 tokens that return `false` on failure instead of reverting, the transfer silently fails while execution continues. `VaultCore.depositFromBet()` then credits `betCollateral[positionId]` without the vault having received tokens.

This is inconsistent with the rest of the codebase: `PositionManager.sol:40` declares `using SafeERC20 for IERC20` and uses `safeTransferFrom` throughout. `VaultManager` does not import SafeERC20 at all.

In practice, the `projectToken` is set by admin during vault creation, and most standard ERC20 implementations (including OpenZeppelin's) revert on failure rather than returning false. This limits the real-world exploitability to non-standard tokens.

### Recommendation

Use `SafeERC20.safeTransferFrom()` in `VaultManager.depositFromBet()` for consistency and defense-in-depth.

### Alleviation

*Pending*

---

# Appendix

## Finding Categories

### Logical Issue

Logical Issue findings detail a fault in the logic of the linked code, such as incorrect state transitions, contradictory behavior between related functions, or flawed assumptions in control flow.

### Volatile Code

Volatile Code findings refer to segments of code that behave unexpectedly on certain edge cases that may result in a vulnerability, including untested code paths and missing validation.

### Mathematical Operations

Mathematical Operation findings relate to mishandling of math formulas, such as overflows, incorrect operations, precision loss, or truncation errors.

### Upgrade Safety

Upgrade Safety findings relate to issues in UUPS proxy upgrade patterns, including missing storage gaps, unguarded initializers, and storage layout incompatibilities.

### Gas Optimization

Gas Optimization findings do not affect the functionality of the code but generate different, more optimal EVM opcodes resulting in a reduction on the total gas cost of a transaction.

### Coding Style

Coding Style findings usually do not affect the generated byte-code but rather comment on how to make the codebase more legible and, as a result, easily maintainable.

## Checksum Calculation Method

The "Checksum" field in the "Audit Scope" section is calculated as the SHA-256 (Secure Hash Algorithm 2 with digest size of 256 bits) digest of the content of each file hosted in the listed source repository under the specified commit.

## Verification

All High and Medium findings include Foundry-based Proof-of-Concept tests located in `test/audit/AuditPoC.t.sol`. All 7 PoC tests pass:

```
forge test --match-path test/audit/AuditPoC.t.sol
# Result: 7 tests passed, 0 failed, 0 skipped
```

| PoC Contract | Finding | Tests | Type |
|---|---|---|---|
| `PoC_H01_StaticCallBreaksFunding` | BLN-01 (High) | 1 | Synthetic storage + assertion |
| `PoC_H02_PendingCloseIgnoresSlippageDeadline` | BLN-02 (High) | 1 | End-to-end flow |
| `PoC_H03_LPRewardsLostAfterWithdrawal` | BLN-03 (Medium) | 2 | Synthetic storage + assertion |
| `PoC_BLN04_PayoutQueueBlocksModuleSwap` | BLN-04 (Medium) | 1 | Storage simulation + expectRevert |
| `PoC_BLN05_CircuitBreakerBypassed` | BLN-05 (Medium) | 1 | End-to-end flow |
| `PoC_BLN06_MultisigStaleConfirmations` | BLN-06 (Medium) | 1 | End-to-end flow |

Informational findings (BLN-07 through BLN-16) are documented without PoCs. BLN-11 and BLN-12 describe intended design behavior and implementation hygiene respectively, not exploitable vulnerabilities.

## Vulnerability Severity Levels

| Level | Description |
|---|---|
| Critical | Directly exploitable vulnerabilities that can lead to immediate loss of user funds, complete protocol compromise, or unauthorized access to all assets. Requires immediate remediation before any deployment. |
| High | Significant vulnerabilities that can lead to loss of funds, broken core protocol functionality, or security bypass under realistic conditions. Should be fixed before mainnet deployment. |
| Medium | Moderate vulnerabilities that can cause unintended behavior, partial loss of functionality, or fund lockups under specific but plausible conditions. Should be addressed in the short term. |
| Low | Minor issues with limited practical impact, such as gas inefficiencies, edge-case behaviors unlikely to be triggered, or design decisions that could be improved. A fix is recommended but not urgent. |
| Informational | Best practice recommendations, code hygiene observations, or design notes that do not represent a direct security risk but improve code quality, maintainability, or consistency. |

---

## Methodology

The Cyberk auditing process follows a routine series of steps that we’ve refined to be as thorough as possible. As part of that routine, our code review includes the following three stages:

 1. Review of the specifications, the accompanying instructions and the resources which have been shared with Cyberk to make sure we understand the size, scope, and functionality of the smart contract.
 2. A manual review of code, which is the process of reading the source code line-by-line in an attempt to identify potential vulnerabilities and amending them.
 3. The final stage is a retroactive comparison to the specification, which is the process of checking whether or not the code does what the specifications, sources, and instructions provided to Cyberk describe them as being able to do.

This process is applied as many times as necessary to achieve the specified results.

---

# Disclaimer

This report is subject to the terms and conditions set forth in the Services Agreement. This report provided in connection with the Services shall be used by the Company only to the extent permitted under the terms and conditions set forth in the Agreement.

This report is not, nor should be considered, an "endorsement" or "disapproval" of any particular project or team. This report is not, nor should be considered, an indication of the economics or value of any "product" or "asset" created by any team or project that contracts for a security assessment. This report does not provide any warranty or guarantee regarding the absolute bug-free nature of the technology analyzed, nor do they provide any indication of the technologies proprietors, business, business model or legal compliance.

This report should not be used in any way to make decisions around investment or involvement with any particular project. This report in no way provides investment advice, nor should be leveraged as investment advice of any sort. This report represents an extensive assessing process intending to help our customers increase the quality of their code while reducing the high level of risk presented by cryptographic tokens and blockchain technology.

Blockchain technology and cryptographic assets present a high level of ongoing risk. Each company and individual are responsible for their own due diligence and continuous security. The goal is to help reduce the attack vectors and the high level of variance associated with utilizing new and consistently changing technologies, and in no way claims any guarantee of security or functionality of the technology analyzed.

---

# About

Cyberk development and security is the vision of a refined team of professional and highly knowledgeable industry leaders who have dedicated themselves to providing excellence in the field of programming, software development and cyber-security risk assessments. Cyberk development and security takes on more than just the responsibility of assessing source code in a timely manner. At Cyberk, we refine and improve the client's product using a combination of manual review and AI driven analytics, resulting in an indisputably superior service. At Cyberk development and security we always strive for quality, timeliness and professionalism.
