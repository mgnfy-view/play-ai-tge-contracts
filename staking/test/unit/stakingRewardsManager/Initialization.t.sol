// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IERC4626 } from "@openzeppelin-contracts-5.3.0/token/ERC20/extensions/ERC4626.sol";

import { Ownable } from "@openzeppelin-contracts-5.3.0/access/Ownable.sol";
import { Test } from "forge-std-1.9.7/src/Test.sol";

import { IStakingRewardsManager } from "@src/interfaces/IStakingRewardsManager.sol";

import { Staking } from "@src/Staking.sol";
import { StakingRewardsManager } from "@src/StakingRewardsManager.sol";
import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { Token } from "@test/mocks/Token.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract StakingRewardsManagerInitializationTest is BaseTest {
    function test_constructorSetsCorrectOwner() external view {
        assertEq(s_stakingRewardsManager.owner(), s_owner);
    }

    function test_constructorSetsCorrectStakingVault() external view {
        assertEq(s_stakingRewardsManager.getStakingVault(), address(s_staking));
    }

    function test_constructorEmitsStakingVaultSetEvent() external {
        vm.expectEmit(true, true, true, true);
        emit IStakingRewardsManager.StakingVaultSet(address(s_staking));

        new StakingRewardsManager(s_owner, address(s_staking));
    }

    function test_constructorRevertsIfStakingVaultIsZeroAddress() external {
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        new StakingRewardsManager(s_owner, address(0));
    }

    function test_constructorRevertsIfOwnerIsZeroAddress() external {
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableInvalidOwner.selector, address(0)));
        new StakingRewardsManager(address(0), address(s_staking));
    }

    function test_constructorSetsEmptyCurrentDistribution() external view {
        IStakingRewardsManager.Distribution memory distribution = s_stakingRewardsManager.getCurrentDistribution();

        assertEq(distribution.distributionAmount, 0);
        assertEq(distribution.distributionSegmentAmount, 0);
        assertEq(distribution.distributionSegments, 0);
        assertEq(distribution.segmentPeriod, 0);
        assertEq(distribution.currentSegment, 0);
        assertEq(distribution.lastDistributionSegmentTimestamp, 0);
        assertEq(distribution.distributedSoFar, 0);
    }
}
