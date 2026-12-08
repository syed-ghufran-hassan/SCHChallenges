// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface INotifyable {
    function notify(uint256 amount) external;
}

contract GoodSamaritan {
    Wallet public wallet;
    Coin public coin;

    constructor() {
        wallet = new Wallet();
        coin = new Coin(address(wallet));
        wallet.setCoin(coin);
    }

    function requestDonation() external returns (bool) {
        try wallet.donate10(msg.sender) {
            return true;
        } catch (bytes memory err) {
            if (keccak256(err) == keccak256(abi.encodeWithSignature("NotEnoughBalance()"))) {
                wallet.transferRemainder(msg.sender);
                return false;
            }
            return false;
        }
    }
}

contract Coin {
    mapping(address => uint256) public balances;
    error InsufficientBalance(uint256 current, uint256 required);

    constructor(address wallet) {
        balances[wallet] = 1_000_000;
    }

    function transfer(address dest, uint256 amount) external {
        uint256 current = balances[msg.sender];
        if (amount > current) revert InsufficientBalance(current, amount);
        balances[msg.sender] -= amount;
        balances[dest] += amount;
        if (dest.code.length != 0) INotifyable(dest).notify(amount);
    }
}

contract Wallet {
    address public owner = msg.sender;
    Coin public coin;
    error OnlyOwner();
    error NotEnoughBalance();
    modifier onlyOwner() {
        if (msg.sender != owner) revert OnlyOwner();
        _;
    }

    function setCoin(Coin next) external onlyOwner {
        coin = next;
    }

    function donate10(address dest) external onlyOwner {
        if (coin.balances(address(this)) < 10) revert NotEnoughBalance();
        coin.transfer(dest, 10);
    }

    function transferRemainder(address dest) external onlyOwner {
        coin.transfer(dest, coin.balances(address(this)));
    }
}
