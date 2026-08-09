pragma solidity ^0.5.16;

import "../lib/SafeMathLib.sol";

contract HakataIsland {
    using SafeMathLib for uint;
    uint internal trx = 1000000;
    uint internal cap = 3000;
    uint internal max_cap = uint(trx.mul(cap));
    uint internal bonusLimit = uint(trx.mul(20));
    uint internal sendLimit = uint(trx.mul(100));
    uint internal withdrawLimit = uint(trx.mul(15));

    function setcap(uint captrx) internal {
        cap = captrx;
        bonusLimit = cap.mul(trx);
    }

    function max_cap_trx() internal view returns (uint) {
        return trx.mul(cap);
    }

    function max_cap_int() internal view returns (uint) {
        return cap;
    }

    function getLevel(uint value) public view returns (uint) {
        if (value >= 1 * trx && value <= 600 * trx) {
            return 1;
        }
        if (value >= 601 * trx && value <= 1600 * trx) {
            return 2;
        }
        if (value >= 1601 * trx && value <= max_cap_trx()) {
            return 3;
        }
        return 0;
    }

    function getEmc(uint value) public view returns (uint) {
        if (value >= 1 * trx && value <= 600 * trx) {
            return 1;
        }
        if (value >= 601 * trx && value <= 1600 * trx) {
            return 7;
        }
        if (value >= 1601 * trx && value <= max_cap_trx()) {
            return 3;
        }
        return 0;
    }

    function getNodeLevel(uint value) public view returns (uint) {
        if (value >= 1 * trx && value <= 600 * trx) {
            return 1;
        }
        if (value >= 601 * trx && value <= 1600 * trx) {
            return 2;
        }
        if (value >= 1601 * trx) {
            return 3;
        }
        return 0;
    }

    //input amount reward multiplier
    function inputRewardByLv(uint level) public pure returns (uint) {
        if (level == 1) {
            return 5;
        }
        if (level == 2) {
            return 7;
        }
        if (level == 3) {
            return 10;
        }
        return 0;
    }

    //node reward multiplier
    function nodeRewardbyLv(uint level) public pure returns (uint) {
        if (level == 1) {
            return 3;
        }
        if (level == 2) {
            return 6;
        }
        if (level == 3) {
            return 10;
        }
        return 0;
    }

    //generation level and my level
    function generationMulbyLv(uint level, uint times) public pure returns (uint){
        if (level == 1 && times == 1) {
            return 50;
        }
        if (level == 2 && times == 1) {
            return 70;
        }
        if (level == 2 && times == 2) {
            return 50;
        }
        if (level == 3) {
            if (times == 1) {
                return 100;
            }
            if (times == 2) {
                return 70;
            }
            if (times == 3) {
                return 50;
            }
            if (times >= 4 && times <= 10) {
                return 10;
            }
            if (times >= 11 && times <= 20) {
                return 5;
            }
            if (times >= 21) {
                return 1;
            }
        }
        return 0;
    }

    function compareStr(string memory src, string memory src_compared) public pure returns (bool) {
        if (keccak256(abi.encodePacked(src)) == keccak256(abi.encodePacked(src_compared))) {
            return true;
        }
        return false;
    }
}
