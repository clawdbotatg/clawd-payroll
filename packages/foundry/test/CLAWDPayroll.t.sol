// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "forge-std/Test.sol";
import "../contracts/CLAWDPayroll.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockCLAWD is ERC20 {
    constructor() ERC20("CLAWD","CLAWD") { _mint(msg.sender, 100e27); }
}

contract CLAWDPayrollTest is Test {
    CLAWDPayroll public payroll;
    MockCLAWD public clawd;
    address owner = address(0xBEEF);
    address emp1 = address(0xA11CE);
    address emp2 = address(0xB0B);
    address constant DEAD = 0x000000000000000000000000000000000000dEaD;
    uint256 constant SALARY = 10000 * 1e18;

    function setUp() public {
        clawd = new MockCLAWD();
        payroll = new CLAWDPayroll(address(clawd), owner);
        clawd.transfer(address(payroll), 10e24);
        vm.prank(owner); payroll.addEmployee(emp1, SALARY);
        vm.prank(owner); payroll.addEmployee(emp2, SALARY / 2);
    }

    function test_AddEmployee() public {
        assertEq(payroll.employeeCount(), 2);
    }

    function test_RunPayroll() public {
        uint256 deadBefore = clawd.balanceOf(DEAD);
        vm.prank(owner); payroll.runPayroll();
        // 10000 * 1% + 5000 * 1% = 150 CLAWD burned
        assertEq(clawd.balanceOf(DEAD), deadBefore + SALARY / 100 + (SALARY / 2) / 100);
    }

    function test_RevertTooSoon() public {
        vm.prank(owner); payroll.runPayroll();
        vm.prank(owner);
        vm.expectRevert(bytes("Too soon"));
        payroll.runPayroll();
    }

    function test_AfterPeriod() public {
        vm.prank(owner); payroll.runPayroll();
        vm.warp(block.timestamp + 1 days);
        vm.prank(owner); payroll.runPayroll();
        assertEq(payroll.totalPaid(), (SALARY * 99 / 100 + (SALARY / 2) * 99 / 100) * 2);
    }

    function test_RemoveEmployee() public {
        vm.prank(owner); payroll.removeEmployee(1);
        uint256 deadBefore = clawd.balanceOf(DEAD);
        vm.prank(owner); payroll.runPayroll();
        assertEq(clawd.balanceOf(DEAD), deadBefore + SALARY / 100);
    }

    function test_Stats() public {
        vm.prank(owner); payroll.runPayroll();
        assertTrue(payroll.totalBurned() > 0);
        assertTrue(payroll.totalPaid() > 0);
    }
}
