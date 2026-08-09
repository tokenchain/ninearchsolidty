pragma solidity ^0.5.16;

import "../lib/SafeMathLib.sol";
import "../lib/PhiPhiIslands.sol";

contract MegaIsland is TrxTool {

    uint internal cap = 20000;
    // only display in trx
    uint internal _level11 = 1;
    uint internal _level12 = 600;
    uint internal _level21 = 601;
    uint internal _level22 = 1000;
    uint internal _level31 = 1001;
    uint internal _level32 = cap;
    //price capture limit here
    uint internal max_cap = uint(trx.mul(cap));
    uint internal bonusLimit = uint(trx.mul(5000));
    uint internal sendLimit = uint(trx.mul(1000));
    uint internal withdrawLimit = uint(trx.mul(10000));
    //auto price part
    bool internal auto_price_increase_mode = false;
    uint internal count_new_members = 0;
    uint internal member_cap_limit = 0;
    //level 1 capital for extra liquidity
    uint internal growth_capital_x1 = 5;
    //level 2 capital for extra liquidity
    uint internal growth_capital_x2 = 10;
    //level 3 capital for extra liquidity
    uint internal growth_capital_x3 = 30;


    function _setIncreaseMemberCaptureLimit(uint capture_count) internal {
        member_cap_limit = capture_count;
    }

    function _hardBonus(uint256 bonus, uint256 send, uint256 withd) internal {
        //day bonus limit
        bonusLimit = trx.mul(bonus);
        sendLimit = trx.mul(send);
        withdrawLimit = trx.mul(withd);
    }

    function _max_cap() internal view returns (uint) {
        return trx.mul(cap);
    }


    function toggle_auto_price() internal returns (bool){
        auto_price_increase_mode = !auto_price_increase_mode;
        return auto_price_increase_mode;
    }

    function checkNewMember() internal {
        if (auto_price_increase_mode) {
            count_new_members++;
            if (count_new_members > member_cap_limit) {
                count_new_members = 0;
                risePriceByOnePercent();
            }
        }
    }

    //adjusting price plan by increase of ONE percent
    function risePriceByOnePercent() private {
        _level12 = _level12.mul(101).div(100).ceil(1);
        _level21 = _level12.add(1);
        _level22 = _level22.mul(101).div(100).ceil(1);
        _level31 = _level22.add(1);
        _level32 = _level32.mul(101).div(100).ceil(1);
        cap = _level32;
    }

    function hardGrowthLevel(uint256 l12, uint256 l22, uint256 l32) internal {
        growth_capital_x1 = l12;
        growth_capital_x2 = l22;
        growth_capital_x3 = l32;
    }

    function hardPriceLevel(uint256 l12, uint256 l22, uint256 l32) internal {
        _level12 = l12;
        _level21 = l12.add(1);
        _level22 = l22;
        _level31 = l22.add(1);
        _level32 = l32;
        cap = l32;
    }

    //get price plan
    function getPriceLevels() public view returns (uint256, uint256, uint256, uint256, uint256, uint256){
        return (
        trx,
        _level12.mul(trx),
        _level21.mul(trx),
        _level22.mul(trx),
        _level31.mul(trx),
        _level32.mul(trx)
        );
    }
    // node reward from freeze amount
    function getNodeLevel(uint value) public view returns (uint) {
        if (value >= trx && value <= _level12.mul(trx)) {
            return 1;
        }
        if (value > _level12.mul(trx) && value <= _level22.mul(trx)) {
            return 2;
        }
        if (value > _level22.mul(trx)) {
            return 3;
        }
        return 0;
    }

    // determine level by investment size
    function getLevel(uint value) public view returns (uint) {
        if (value >= trx && value <= _level12.mul(trx)) {
            return 1;
        }
        if (value >= _level21.mul(trx) && value <= _level22.mul(trx)) {
            return 2;
        }
        if (value >= _level31.mul(trx) && value <= _max_cap()) {
            return 3;
        }
        if (value > _max_cap()) {
            return 4;
        }
        return 0;
    }

    function getQueneLevel(uint value) public view returns (uint) {
        uint fixed_qlv1 = trx.mul(500);
        uint _qlevel12 = _level12.mul(growth_capital_x1).ceil(1);
        uint _qlevel22 = _level22.mul(growth_capital_x2).ceil(1);
        uint _qlevel32 = _level32.mul(growth_capital_x3).ceil(1);
        if (value < fixed_qlv1) {
            return 0;
        }
        if (value >= fixed_qlv1 && value <= _qlevel12.mul(trx)) {
            return 1;
        }
        if (value > _qlevel12.mul(trx) && value <= _qlevel22.mul(trx)) {
            return 2;
        }
        if (value > _qlevel22.mul(trx) && value <= _qlevel32.mul(trx)) {
            return 3;
        }
        if (value > _qlevel32.mul(trx)) {
            return 4;
        }
        return 0;
    }

    // unused reward factor
    function getEmc(uint value) public view returns (uint) {
        if (value >= trx && value <= _level12.mul(trx)) {
            return 1;
        }
        if (value >= _level21.mul(trx) && value <= _level22.mul(trx)) {
            return 7;
        }
        if (value >= _level31.mul(trx) && value <= _max_cap()) {
            return 3;
        }
        if (value >= _max_cap()) {
            return 4;
        }
        return 0;
    }


    //input amount reward multiplier - daily interest
    function static_income_factor(uint level) public pure returns (uint) {
        if (level == 1) {
            //0.5%
            return 5;
        }
        if (level == 2) {
            //0.7%
            return 7;
        }
        if (level == 3) {
            //1%
            return 10;
        }
        if (level == 4) {
            //2%
            return 20;
        }
        return 0;
    }

    //node reward multiplier
    function nodeReward(uint level) public pure returns (uint) {
        if (level == 1) {
            return 3;
            // 30%
        }
        if (level == 2) {
            return 6;
            //60%
        }
        if (level >= 3) {
            return 10;
            //100%
        }
        return 0;
    }

    //generation level and my level
    function generation_multiplier_factory(uint level, uint times) public pure returns (uint){
        if (level == 1 && times == 1) {
            return 50;
        }
        if (level == 2 && times == 1) {
            return 70;
        }
        if (level == 2 && times == 2) {
            return 50;
        }
        if (level == 3 || level == 4 || level >= 5) {
            if (times == 1) {
                return 100;
            }
            if (times == 2) {
                return 70;
            }
            if (times == 3) {
                return 30;
            }
            if (times >= 4 && times <= 10) {
                return 8;
            }
            if (times >= 11 && times <= 20) {
                return 3;
            }
            if (times >= 21) {
                return 1;
            }
        }
        return 0;
    }

    function vasFunnel(uint amount) internal pure returns (uint){
        uint t = amount.div(trx).ceil(1);
        uint r = 1;
        if (t >= 30) {
            r = 2;
        } else if (t >= 200) {
            r = 4;
        } else if (t >= 500) {
            r = 8;
        } else if (t >= 600) {
            r = 16;
        } else if (t >= 1000) {
            r = 32;
        } else if (t >= 6000) {
            r = 64;
        } else if (t >= 10000) {
            r = 128;
        } else if (t >= 38400) {
            r = 256;
        } else if (t >= 76800) {
            r = 512;
        } else if (t >= 153600) {
            r = 1024;
        } else if (t >= 307200) {
            r = 2048;
        } else if (t >= 614400) {
            r = 4096;
        } else if (t >= 1228800) {
            r = 8192;
        } else if (t >= 2457600) {
            r = 16384;
        } else if (t >= 4915200) {
            r = 32768;
        } else if (t >= 9830400) {
            r = 65536;
        } else if (t >= 19660800) {
            r = 131072;
        } else if (r < 300) {
            r = 1;
        }
        return r;
    }


}