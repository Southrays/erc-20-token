//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;
import {Test} from "forge-std/Test.sol";
import {KariToken} from "../src/KariToken.sol";

contract KariTokenTests is Test {
    //////////////////////////////////
    /////      Variables       //////
    ////////////////////////////////
    KariToken public kariToken;
    address owner;
    address user1;
    address user2;

    uint256 public constant TOTAL_SUPPLY = 100000e18;
    uint256 public constant DECIMALS = 18;
    uint256 public constant AMOUNT = 100;
    uint256 public constant DOUBLE_AMOUNT = 200;
    uint256 public constant EXCESS_AMOUNT = TOTAL_SUPPLY + AMOUNT;



    ///////////////////////////////
    /////      Set Up       //////
    /////////////////////////////
    function setUp() public {
        owner = makeAddr("owner");
        vm.deal(owner, 10 ether);
        vm.prank(owner);
        kariToken = new KariToken();

        user1 = makeAddr("user1");
        vm.deal(user1, 10 ether);
        user2 = makeAddr("user2");
        vm.deal(user2, 10 ether);
    }

    /////////////////////////////////////////
    /////      Constructor Test       //////
    ///////////////////////////////////////
    function testInitialSetUp() public view {
        assertEq(kariToken.name(), "KariToken");
        assertEq(kariToken.symbol(), "KARI");
        assertEq(kariToken.totalSupply(), TOTAL_SUPPLY);
        assertEq(kariToken.decimals(), DECIMALS);
        assertEq(kariToken.s_owner(), owner);
        assertEq(kariToken.balanceOf(owner), TOTAL_SUPPLY);
    }

    ///////////////////////////////////////
    /////      Transfer Tests       //////
    /////////////////////////////////////
    function testTransfer() public {
        vm.prank(owner);
        kariToken.transfer(user1, AMOUNT);

        uint256 receiverTokenBalance = kariToken.balanceOf(user1);

        assertEq(receiverTokenBalance, AMOUNT);
    }


    function testTransferUpdatesUsersBalances() public {
        uint256 initialSenderBalance = kariToken.s_balances(owner);
        uint256 initialRecieverBalance = kariToken.s_balances(user1);
        vm.prank(owner);
        kariToken.transfer(user1, AMOUNT);

        uint256 finalSenderBalance = kariToken.s_balances(owner);
        uint256 finalReceiverBalance = kariToken.s_balances(user1);

        assertEq(finalSenderBalance, initialSenderBalance - AMOUNT);
        assertEq(finalReceiverBalance, initialRecieverBalance + AMOUNT);
    }


    function testRevertIfUserDoesNotHaveEnoughTokens() public {
        vm.prank(user2);
        vm.expectRevert(KariToken.YouDoNotHaveEnoughKari.selector);
        kariToken.transfer(user1, AMOUNT);
    }


    function testRevertIfTransferredToContract() public {
        vm.prank(owner);
        vm.expectRevert(KariToken.InvalidAddress.selector);
        kariToken.transfer(address(0), AMOUNT);
    }


    function testEmitTransfer() public {
        vm.prank(owner);
        vm.expectEmit(true, true, true, true, address(kariToken));
        emit KariToken.Transfer(owner, user1, AMOUNT);
        kariToken.transfer(user1, AMOUNT);
    }

    ///////////////////////////////////////////
    /////      TransferFrom Tests       //////
    /////////////////////////////////////////
    function testTransferFrom() public {
        vm.prank(owner);
        kariToken.approve(user1, AMOUNT);

        vm.prank(user1);
        kariToken.transferFrom(owner, user2, AMOUNT);

        uint256 user2Balance = kariToken.balanceOf(user2);

        assertEq(user2Balance, AMOUNT);
    }


    function testTransferFromUpdatesBalances() public {
        uint256 initialSenderBalance = kariToken.s_balances(owner);
        uint256 initialRecieverBalance = kariToken.s_balances(user2);
        vm.prank(owner);
        kariToken.approve(user1, AMOUNT);

        vm.prank(user1);
        kariToken.transferFrom(owner, user2, AMOUNT);

        uint256 finalSenderBalance = kariToken.s_balances(owner);
        uint256 finalReceiverBalance = kariToken.s_balances(user2);

        assertEq(finalSenderBalance, initialSenderBalance - AMOUNT);
        assertEq(finalReceiverBalance, initialRecieverBalance + AMOUNT);
    }


    function testTransferFromEmitsEvent() public {
        vm.prank(owner);
        kariToken.approve(user1, AMOUNT);

        vm.prank(user1);
        vm.expectEmit(true, true, true, true);
        emit KariToken.Transfer(owner, user2, AMOUNT);
        kariToken.transferFrom(owner, user2, AMOUNT);
    }


    function testRevertIfZeroAddressIsPut() public {
        vm.prank(owner);
        kariToken.approve(user1, AMOUNT);

        vm.prank(user1);
        vm.expectRevert(KariToken.InvalidAddress.selector);
        kariToken.transferFrom(owner, address(0), AMOUNT);
    }


    function testRevertIfSpenderIsNotApproved() public {
        vm.prank(user1);
        vm.expectRevert(KariToken.YouDoNotHaveEnoughKari.selector);
        kariToken.transferFrom(owner, user2, AMOUNT);
    }


    function testRevertIfSpenderSpendsMoreThanTheyAreAllowed() public {
        vm.prank(owner);
        kariToken.approve(user1, AMOUNT);

        vm.prank(user1);
        vm.expectRevert(KariToken.YouDoNotHaveEnoughKari.selector);
        kariToken.transferFrom(owner, user2, DOUBLE_AMOUNT);
    }

    //////////////////////////////////////
    /////      Approve Tests       //////
    ////////////////////////////////////
    function testApprove() public {
        vm.prank(owner);
        kariToken.approve(user1, AMOUNT);

        uint256 allowedSpend = kariToken.allowance(owner, user1);

        assertEq(allowedSpend, AMOUNT);
    }


    function testApproveUpdatesAllowances() public {
        uint256 initialSpenderAllowance = kariToken.allowance(owner, user1);
        
        vm.prank(owner);
        kariToken.approve(user1, AMOUNT);

        uint256 currentSpenderAllowance = kariToken.allowance(owner, user1);

        assertEq(currentSpenderAllowance, initialSpenderAllowance + AMOUNT);
    }


    function testApproveEmitsEvent() public {
        vm.prank(owner);
        vm.expectEmit(true, true, true, true);
        emit KariToken.Approval(owner, user1, AMOUNT);
        kariToken.approve(user1, AMOUNT);
    }


    function testRevertIfTokenHolderApprovesMoreEthThanTheyHave() public {
        vm.prank(owner);
        vm.expectRevert(KariToken.YouDoNotHaveEnoughKari.selector);
        kariToken.approve(user1, EXCESS_AMOUNT);
    }

    /////////////////////////////////////////////////
    /////      Increase Allowance Tests       //////
    ///////////////////////////////////////////////
    function testIncreaseAllowance() public {
        vm.prank(owner);
        kariToken.approve(user1, AMOUNT);

        uint256 initialSpenderAllowance = kariToken.allowance(owner, user1);

        vm.prank(owner);
        kariToken.increaseAllowance(user1, AMOUNT);

        uint256 currentSpenderAllowance = kariToken.allowance(owner, user1);

        assertEq(currentSpenderAllowance, initialSpenderAllowance + AMOUNT);
    }


    function testEmitIncreaseAllowance() public {
        vm.prank(owner);
        vm.expectEmit(true, true, true, true);
        emit KariToken.Approval(owner, user1, AMOUNT);
        kariToken.increaseAllowance(user1, AMOUNT);
    }


    function testRevertIfAllowanceOfZeroAddressIsIncreased() public {
        vm.prank(owner);
        vm.expectRevert(KariToken.InvalidAddress.selector);
        kariToken.increaseAllowance(address(0), AMOUNT);
    }


    function testRevertIfTokenHolderDoesNotHaveEnoughEth() public {
        vm.prank(owner);
        vm.expectRevert(KariToken.YouDoNotHaveEnoughKari.selector);
        kariToken.increaseAllowance(user1, EXCESS_AMOUNT);
    }

    /////////////////////////////////////////////////
    /////      Decrease Allowance Tests       //////
    ///////////////////////////////////////////////
    function testDecreaseAllowance() public {
        vm.prank(owner);
        kariToken.approve(user1, DOUBLE_AMOUNT);

        uint256 initialSpenderAllowance = kariToken.allowance(owner, user1);

        vm.prank(owner);
        kariToken.decreaseAllowance(user1, AMOUNT);

        uint256 currentSpenderAllowance = kariToken.allowance(owner, user1);

        assertEq(currentSpenderAllowance, initialSpenderAllowance - AMOUNT);
    }


    function testEmitDecreasedAllowance() public {
        vm.prank(owner);
        kariToken.approve(user1, DOUBLE_AMOUNT);

        vm.prank(owner);
        vm.expectEmit(true, true, true, true);
        emit KariToken.Approval(owner, user1, AMOUNT);
        kariToken.decreaseAllowance(user1, AMOUNT);
    }


    function testRevertIfAllowanceOfZeroAddressIsDecreased() public {
        vm.prank(owner);
        vm.expectRevert(KariToken.InvalidAddress.selector);
        kariToken.decreaseAllowance(address(0), AMOUNT);
    }




    /////////////////////////////////////////////////
    /////      Transfer Ownership Tests       //////
    ///////////////////////////////////////////////
    function testTransferOwnership() public {
        vm.prank(owner);
        kariToken.transferOwnership(user1);
    }


    function testEmitTransferOwnership() public {
        vm.prank(owner);
        vm.expectEmit(true, true, false, true);
        emit KariToken.OwnershipTransferred(owner, user1);
        kariToken.transferOwnership(user1);
    }


    function testRevertIfOwnershipTransferIsToZeroAddress() public {
        vm.prank(owner);
        vm.expectRevert(KariToken.InvalidAddress.selector);
        kariToken.transferOwnership(address(0));
    }


    function testRevertIfOwnerTransfersOwnershipToThemselves() public {
        vm.prank(owner);
        vm.expectRevert(KariToken.YouAreAlreadyTheOwner.selector);
        kariToken.transferOwnership(owner);
    }


    function testRevertIfUserIsNotTheOwner() public {
        vm.prank(user1);
        vm.expectRevert(KariToken.MustBeOwner.selector);
        kariToken.transferOwnership(user2);
    }

    ///////////////////////////////////
    /////      Mint Tests       //////
    /////////////////////////////////
    function testMint() public {
        uint256 previousTotalSupply = kariToken.totalSupply();
        uint256 previousUserBalance = kariToken.balanceOf(owner);

        vm.prank(owner);
        kariToken.mint(AMOUNT);

        uint256 currentTotalSupply = kariToken.totalSupply();
        uint256 currentUserBalance = kariToken.balanceOf(owner);

        assertEq(currentTotalSupply, previousTotalSupply + AMOUNT);
        assertEq(currentUserBalance, previousUserBalance + AMOUNT);
    }


    function testEmitMint() public {
        vm.prank(owner);
        vm.expectEmit(true, false, false, true);
        emit KariToken.Mint(AMOUNT);
        kariToken.mint(AMOUNT);
    }


    function testEmitMintTransfer() public {
        vm.prank(owner);
        vm.expectEmit(true, false, false, true);
        emit KariToken.Transfer(address(0), owner, AMOUNT);
        kariToken.mint(AMOUNT);
    }


    function testRevertIfMinterIsNotOwner() public {
        vm.prank(user1);
        vm.expectRevert(KariToken.MustBeOwner.selector);
        kariToken.mint(AMOUNT);
    }

    ///////////////////////////////////
    /////      Burn Tests       //////
    /////////////////////////////////
    function testBurn() public {
        uint256 previousTotalSupply = kariToken.totalSupply();
        uint256 previousUserBalance = kariToken.balanceOf(owner);

        vm.prank(owner);
        kariToken.burn(AMOUNT);

        uint256 currentTotalSupply = kariToken.totalSupply();
        uint256 currentUserBalance = kariToken.balanceOf(owner);

        assertEq(previousTotalSupply, currentTotalSupply + AMOUNT);
        assertEq(previousUserBalance, currentUserBalance + AMOUNT);
    }


    function testEmitBurn() public {
        vm.prank(owner);
        vm.expectEmit(true, false, false, true);
        emit KariToken.Burn(AMOUNT);
        kariToken.burn(AMOUNT);
    }


    function testEmitBurnTransfer() public {
        vm.prank(owner);
        vm.expectEmit(true, false, false, true);
        emit KariToken.Transfer(owner, address(0), AMOUNT);
        kariToken.burn(AMOUNT);
    }


    function testRevertIfBurnerIsNotOwner() public {
        vm.prank(user1);
        vm.expectRevert(KariToken.MustBeOwner.selector);
        kariToken.burn(AMOUNT);
    }


    //////////////////////////////////////////
    /////      Pure & View Tests       //////
    ////////////////////////////////////////

    ///////////////////////////////////////////
    /////      Total Supply Tests       //////
    /////////////////////////////////////////
    function testTotalSupply() public view {
        uint256 totalSupply = kariToken.totalSupply();

        assertEq(totalSupply, TOTAL_SUPPLY);
    }

    /////////////////////////////////////////
    /////      BalanceOf Tests       //////
    ///////////////////////////////////////
    function testBalanceOf() public {
        vm.prank(owner);
        kariToken.transfer(user1, AMOUNT);

        uint256 user1Balance = kariToken.balanceOf(user1);

        assertEq(user1Balance, AMOUNT);
    }

    ////////////////////////////////////////
    /////      Allowance Tests       //////
    //////////////////////////////////////
    function testAllowance() public {
        vm.prank(owner);
        kariToken.approve(user1, AMOUNT);

        uint256 allowance = kariToken.allowance(owner, user1);

        assertEq(allowance, AMOUNT);
    }
}