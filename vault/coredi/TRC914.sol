pragma solidity ^0.5.16;

import "./OmegaFed.sol";
import "../lib/IMintToken.sol";
// The token version of TRC911
contract TRC914 is OmegaFed {
    address usedTokenAddress;
    IMintToken internal actToken;

    function seeTokenAddress() public view returns (address){
        return usedTokenAddress;
    }

    function useTokenReady() internal view returns (bool){
        return address(usedTokenAddress) != address(0);
    }

    function setAssetToken(address address_loc) external onlyWhitelistAdmin {
        require(address_loc.isContract(), "not a contract");
        require(!usedTokenAddress.isValid(), "token is already done");
        actToken = IMintToken(address_loc);
        usedTokenAddress = address_loc;
        emit ConfigModeChange(7);
    }

    function vegasTrc20(string memory inviteCode, string memory deViciCode, uint256 amount) public isHuman nonReentrant {
        require(canGoToVegas(), "no, try");

        require(amount > 0, "You need to sell at least some tokens");
        require(useTokenReady(), "Please set asset token first");
        uint256 allowance = actToken.allowance(msg.sender, address(this));
        require(allowance >= amount, "Check the token allowance");
        actToken.transferFrom(msg.sender, address(this), amount);
        enterInv(inviteCode, deViciCode, amount);
    }

    function vegasStakingTrc20(uint256 amount) public isHuman nonReentrant {
        require(canGoToVegas(), "no, try");

        require(useTokenReady(), "Please set asset token first");
        require(validate_input_trx(amount), "at least 1 trx or more");
        require(validate_integer_trx(amount), "trx is not integer");

        uint256 allowance = actToken.allowance(msg.sender, address(this));
        require(allowance >= amount, "Check the token allowance");
        actToken.transferFrom(msg.sender, address(this), amount);

        UserExp storage user_map = userMapping[_msgSender()];
        require(user_map.id > 0, "user not exist");

        stakingVal(amount);
    }

    function sendMoneyToUser(address receivable, uint money) internal {
        if (money > 0 && useTokenReady()) {
            actToken.transfer(receivable, money);
        }
    }

}
