// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IDetectionBot {
    function handleTransaction(address user, bytes calldata msgData) external;
}

contract Forta {
    mapping(address => IDetectionBot) public usersDetectionBots;
    mapping(address => uint256) public botRaisedAlerts;

    function setDetectionBot(address bot) external {
        usersDetectionBots[msg.sender] = IDetectionBot(bot);
    }

    function notify(address user, bytes calldata data) external {
        if (address(usersDetectionBots[user]) != address(0)) {
            try usersDetectionBots[user].handleTransaction(user, data) {} catch {}
        }
    }

    function raiseAlert(address user) external {
        if (address(usersDetectionBots[user]) == msg.sender) botRaisedAlerts[msg.sender]++;
    }
}

contract LegacyToken {
    mapping(address => uint256) public balanceOf;
    address public delegate;

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
    }

    function delegateToNewContract(address next) external {
        delegate = next;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        if (delegate != address(0)) return DoubleEntryPoint(delegate).delegateTransfer(to, amount, msg.sender);
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        return true;
    }
}

contract CryptoVault {
    address public sweptTokensRecipient;
    address public underlying;

    constructor(address recipient) {
        sweptTokensRecipient = recipient;
    }

    function setUnderlying(address token) external {
        require(underlying == address(0), "Already set");
        underlying = token;
    }

    function sweepToken(address token) external {
        require(token != underlying, "Can't transfer underlying token");
        LegacyToken(token).transfer(sweptTokensRecipient, LegacyToken(token).balanceOf(address(this)));
    }
}

contract DoubleEntryPoint {
    mapping(address => uint256) public balanceOf;
    address public cryptoVault;
    address public player;
    address public delegatedFrom;
    Forta public forta;

    constructor(address legacy, address vault, address forta_, address player_) {
        delegatedFrom = legacy;
        cryptoVault = vault;
        forta = Forta(forta_);
        player = player_;
        balanceOf[vault] = 100 ether;
    }

    function delegateTransfer(address to, uint256 amount, address sender) external returns (bool) {
        require(msg.sender == delegatedFrom, "Not legacy contract");
        address bot = address(forta.usersDetectionBots(player));
        uint256 previous = forta.botRaisedAlerts(bot);
        forta.notify(player, msg.data);
        balanceOf[sender] -= amount;
        balanceOf[to] += amount;
        require(forta.botRaisedAlerts(bot) == previous, "Alert has been triggered, reverting");
        return true;
    }
}
