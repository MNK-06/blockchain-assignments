// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {MultiSigWallet} from "../src/MultiSigWallet.sol";
import {Test} from "forge-std/Test.sol";
contract WalletTarget {
    uint256 public value;
    function setValue(uint256 next) external payable { value = next; }
    function fail() external payable { revert("target rejected"); }
    receive() external payable {}
}
contract MultiSigWalletTest is Test {
    address private constant A = address(0xA1); address private constant B = address(0xB2); address private constant C = address(0xC3);
    MultiSigWallet private wallet;
    WalletTarget private target;
    function setUp() public { wallet = new MultiSigWallet([A, B, C]); target = new WalletTarget(); }
    function testTwoOwnersExecuteCall() public {
        vm.prank(A); uint256 id = wallet.submit(address(target), 0, abi.encodeCall(WalletTarget.setValue, (99)));
        vm.prank(A); wallet.confirm(id); vm.prank(B); wallet.confirm(id);
        vm.prank(C); wallet.execute(id);
        assertEq(target.value(), 99);
        (,,, bool done, uint256 count) = wallet.getTransaction(id);
        assertTrue(done);
        assertEq(count, 2);
    }
    function testNeedsTwoConfirmations() public {
        vm.prank(A); uint256 id = wallet.submit(address(target), 0, ""); vm.prank(A); wallet.confirm(id);
        vm.prank(A); vm.expectRevert(abi.encodeWithSelector(MultiSigWallet.NeedsMoreConfirmations.selector)); wallet.execute(id);
    }
    function testOwnerCanRevokeConfirmation() public {
        vm.prank(A); uint256 id = wallet.submit(address(target), 0, ""); vm.prank(A); wallet.confirm(id); vm.prank(A); wallet.revoke(id);
        (,,,, uint256 count) = wallet.getTransaction(id); assertEq(count, 0);
    }
    function testDuplicateConfirmationReverts() public {
        vm.prank(A); uint256 id = wallet.submit(address(target), 0, ""); vm.prank(A); wallet.confirm(id);
        vm.prank(A); vm.expectRevert(abi.encodeWithSelector(MultiSigWallet.AlreadyConfirmed.selector)); wallet.confirm(id);
    }
    function testNonOwnerCannotSubmit() public {
        vm.expectRevert(abi.encodeWithSelector(MultiSigWallet.NotOwner.selector)); wallet.submit(address(target), 0, "");
    }
    function testRejectedExecutionRevertsAndStaysUnexecuted() public {
        (bool funded,) = address(wallet).call{value: 1 ether}(""); assertTrue(funded);
        vm.prank(A); uint256 id = wallet.submit(address(target), 1 ether, abi.encodeCall(WalletTarget.fail, ()));
        vm.prank(A); wallet.confirm(id); vm.prank(B); wallet.confirm(id);
        vm.prank(A); vm.expectRevert(abi.encodeWithSelector(MultiSigWallet.TransactionFailed.selector)); wallet.execute(id);
        (,,, bool done,) = wallet.getTransaction(id); assertFalse(done);
    }
}
