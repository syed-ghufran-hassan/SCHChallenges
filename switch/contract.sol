// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Switch {
    bool public switchOn;
    bytes4 public offSelector = bytes4(keccak256("turnSwitchOff()"));

    modifier onlyThis() {
        require(msg.sender == address(this), "Only the contract can call this");
        _;
    }
    modifier onlyOff() {
        bytes32[1] memory selector;
        assembly { calldatacopy(selector, 68, 4) }
        require(selector[0] == offSelector, "Can only call off");
        _;
    }

    function flipSwitch(bytes memory data) external onlyOff {
        (bool ok,) = address(this).call(data);
        require(ok, "call failed");
    }

    function turnSwitchOn() external onlyThis {
        switchOn = true;
    }

    function turnSwitchOff() external onlyThis {
        switchOn = false;
    }
}
