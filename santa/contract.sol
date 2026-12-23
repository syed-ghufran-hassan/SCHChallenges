/// @notice Santa's gifts for tonight. Everyone can take one.
contract SantasVault {
    uint256 public constant GIFT = 1 ether;

    uint256 public giftsLeft;
    mapping(address => bool) public hasGift;

    constructor() payable {
        giftsLeft = msg.value / GIFT;
    }

    /// @notice Open one gift. Tell Santa who it is for.
    function openGift(address person) external {
        require(giftsLeft > 0, "SantasVault: no gifts left");
        require(!hasGift[person], "SantasVault: one gift per person");

        hasGift[person] = true;
        giftsLeft -= 1;

        (bool sent,) = msg.sender.call{value: GIFT}("");
        require(sent, "SantasVault: gift not delivered");
    }
}
