pragma solidity ^0.5.16;

import "../openzeppelin-solidity/access/Roles.sol";
import "../openzeppelin-solidity/ownership/Ownable.sol";
import "./SafeMathLib.sol";


contract PhiPhiIslands is Ownable {
    using Roles for Roles.Role;

    Roles.Role private _whitelistAdmins;

    constructor () internal {
    }

    modifier onlyWhitelistAdmin() {
        require(isWhitelistAdmin(_msgSender()) || isOwner(), "WhitelistAdminRole: caller does not have the WhitelistAdmin role");
        _;
    }

    function isWhitelistAdmin(address account) public view returns (bool) {
        return _whitelistAdmins.has(account) || isOwner();
    }

    function addWhitelistAdmin(address account) public onlyOwner {
        _whitelistAdmins.add(account);
    }

    function removeWhitelistAdmin(address account) public onlyOwner {
        _whitelistAdmins.remove(account);
    }

    uint8 internal locked = 0;

    event traillock(uint8 value);

    function isLocked() public view returns (bool){
        return locked==1;
    }
    
    function aliveTest() internal {
        locked = 0;
        emit traillock(locked);
    }

    function endTest() internal {
        locked = 1;
        emit traillock(locked);
    }


    function unlock() external onlyWhitelistAdmin {
        endTest();
    }

    function pulllock() external onlyWhitelistAdmin {
        aliveTest();
    }

    modifier onlyUnlocked(){
        require(locked == 0, "contract is already finalized");
        _;
    }

}