// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title CLAWDPayroll
 * @notice Payroll: owner adds employees, funds contract, runs payroll.
 *         1% burned per payout. Callable once per period (1 day).
 */
contract CLAWDPayroll is Ownable {
    using SafeERC20 for IERC20;

    IERC20 public immutable clawd;
    address public constant DEAD = 0x000000000000000000000000000000000000dEaD;
    uint256 public constant PERIOD = 1 days;

    uint256 public totalBurned;
    uint256 public totalPaid;
    uint256 public lastPayroll;

    struct Employee {
        address addr;
        uint256 salary;
        bool active;
    }

    Employee[] public employees;

    event EmployeeAdded(uint256 indexed id, address addr, uint256 salary);
    event PayrollRun(uint256 totalPayout, uint256 burned, uint256 timestamp);

    constructor(address _clawd, address _owner) Ownable(_owner) {
        clawd = IERC20(_clawd);
    }

    function addEmployee(address addr, uint256 salary) external onlyOwner {
        require(addr != address(0), "Zero addr");
        require(salary >= 100 * 1e18, "Min 100 CLAWD");
        employees.push(Employee(addr, salary, true));
        emit EmployeeAdded(employees.length - 1, addr, salary);
    }

    function removeEmployee(uint256 id) external onlyOwner {
        employees[id].active = false;
    }

    function fund(uint256 amount) external {
        clawd.safeTransferFrom(msg.sender, address(this), amount);
    }

    function runPayroll() external onlyOwner {
        require(lastPayroll == 0 || block.timestamp >= lastPayroll + PERIOD, "Too soon");

        uint256 totalPayout;
        uint256 totalBurn;

        for (uint256 i = 0; i < employees.length; i++) {
            if (!employees[i].active) continue;
            uint256 burnAmt = employees[i].salary / 100;
            uint256 net = employees[i].salary - burnAmt;
            clawd.safeTransfer(DEAD, burnAmt);
            clawd.safeTransfer(employees[i].addr, net);
            totalPayout += net;
            totalBurn += burnAmt;
        }

        totalBurned += totalBurn;
        totalPaid += totalPayout;
        lastPayroll = block.timestamp;

        emit PayrollRun(totalPayout, totalBurn, block.timestamp);
    }

    function employeeCount() external view returns (uint256) {
        return employees.length;
    }

    function balance() external view returns (uint256) {
        return clawd.balanceOf(address(this));
    }
}
