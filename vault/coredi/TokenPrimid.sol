pragma solidity ^0.5.16;
pragma experimental ABIEncoderV2;

import "./OmegaFed.sol";
// contract improved by 2020 november
// the only TRON contract game coin
// project rox

contract TokenPrimid is OmegaFed {

 // select the person for each time frame interval
    // release key to the last 2 percent of players
    // for each 1 hour
    function election() external onlyWhitelistAdmin {
        require(isCritical(), "not-dangerous");
        uint lined = rLineMap[rid].length;
        uint lastTenPercentPeopleCount = lined.sub(lined.mul(2).div(100).ceil(1));
        for (uint i = lined; i > lastTenPercentPeopleCount; i--) {
            uint userid = rLineMap[rid][i];
            address addressTarget = indexMapping[userid];
            User memory user_pu = rUserMapping[rid][addressTarget];
            if (user_pu.liquidityLevel == 1) {
                mintNewToken(addressTarget, 100000);
            }
            if (user_pu.liquidityLevel == 2) {
                mintNewToken(addressTarget, 200000);
            }
            if (user_pu.liquidityLevel == 3) {
                mintNewToken(addressTarget, 1000000);
            }
            if (user_pu.liquidityLevel == 4) {
                mintNewToken(addressTarget, 10000000);
            }
        }
    }


    function isCritical() private view returns (bool){
        uint money_level = address(this).balance.div(rInvestLot[rid]).mul(1000).ceil(1);
        uint level_critical = 50;
        return money_level <= level_critical;
    }

}
