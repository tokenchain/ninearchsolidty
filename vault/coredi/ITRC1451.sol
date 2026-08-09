pragma solidity ^0.5.16;
//pragma experimental ABIEncoderV2;

import "../lib/SafeMathLib.sol";
import "./NumAlgo.sol";
import "../lib/Mississauga.sol";
import "../lib/PhiPhiIslands.sol";
import "../lib/IMintToken.sol";
import "../lib/ReentrancyGuard.sol";
// contract improved by 2020 november
// the only TRON contract game coin
// project rox
contract ITRC1451 is NumAlgo, PhiPhiIslands, Mississauga, ReentrancyGuard {

    function getTokenPriceLevel() public view returns (uint);


    function canGoToVegas() public view returns (bool);


    function confirmInviteCode(string memory code) public view returns (bool);

    function getUserAddressByCode(string memory code) public view returns (address);

    function clockInfo() external onlyWhitelistAdmin view returns (
        uint _withdraw_interval,
        uint _travel_time,
        uint _end_period,
        uint _mature_circles,
        uint _level_life,
        uint _level_start,
        uint _phase_start,
        uint _next_gate,
        uint _next_level_time
    );

    function shenzhen() public view returns (uint[31] memory sysInfod);

    function getUserByAddress(address member, uint roundId) external view returns
    (uint[21] memory info, string memory inviteCode, string memory deViciCode);

    // query the user address by their ID
    function getUserAddressById(uint id) external onlyWhitelistAdmin view returns (address);

    // query the user ID by round ID
    function getLineUserId(uint index, uint rouId) external onlyWhitelistAdmin view returns (uint);

    function bang(uint time) external onlyOwner;

    function stopImport() external onlyWhitelistAdmin;

    /**

     12 hours = 720 minutes

     classic:
     withdraw_interval = 12
     travel_time = 720
     reborn_time = 1
     mature_circles = 5
     (12,720,1,5)

    **/
    function clockSetting(
        uint withdraw_interval_min,
        uint travel_time_min,
        uint reborn_hr,
        uint level_lf_min,
        uint next_min,
        uint mature_circles_t) external onlyOwner ;

    function isBlueprint() external view returns (bool);

    function isSink() external view returns (bool);


    // remove the contract and collected all the money..
    function contractInvalidate() public onlyWhitelistAdmin onlyUnlocked ;

    // eat and ends the round
    function katana() public onlyWhitelistAdmin onlyUnlocked ;

    function treeShake(uint amount) public onlyWhitelistAdmin onlyUnlocked ;

    function roseShake(uint amount) public onlyWhitelistAdmin returns (uint);

}
