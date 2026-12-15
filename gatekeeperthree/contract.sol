
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SimpleTrick {
    GatekeeperThree public target;
    address public trick;
    uint256 private password = block.timestamp;

    constructor(address payable target_) {
        target = GatekeeperThree(target_);
    }

    function checkPassword(uint256 candidate) external returns (bool) {
        if (candidate == password) return true;
        password = block.timestamp;
        return false;
    }

    function trickInit() external {
        trick = address(this);
    }
}

contract GatekeeperThree {
    address public owner;
    address public entrant;
    bool public allowEntrance;
    SimpleTrick public trick;

    function construct0r() external {
        owner = msg.sender;
    }

    function createTrick() external {
        trick = new SimpleTrick(payable(address(this)));
        trick.trickInit();
    }

    function getAllowance(uint256 password) external {
        if (trick.checkPassword(password)) allowEntrance = true;
    }

    function enter() external {
        require(msg.sender == owner && tx.origin != owner, "gate one");
        require(allowEntrance, "gate two");
        if (address(this).balance > 0.001 ether && !payable(owner).send(0.001 ether)) entrant = tx.origin;
    }

    receive() external payable {}
}
