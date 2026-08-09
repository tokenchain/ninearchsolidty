pragma solidity ^0.5.16;

contract IMasonicCoal {
    function getTokenPriceLevel() public view returns (uint);

    function cancelOffer() external;

    function makeOffer(uint sales_amount) external;

    function getListing(uint round_id) external view returns (uint total, address[] memory accounts, uint[] memory prices);

    function getAccountDataListed(address member, uint roundId) external view returns (uint[21] memory accountinfo);
}
