//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;
import "./DeployHelpers.s.sol";
import { DeployCLAWDPayroll } from "./DeployCLAWDPayroll.s.sol";
contract DeployScript is ScaffoldETHDeploy {
  function run() external { DeployCLAWDPayroll d = new DeployCLAWDPayroll(); d.run(); }
}
