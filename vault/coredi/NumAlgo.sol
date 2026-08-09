pragma solidity ^0.5.16;

import "../lib/SafeMathLib.sol";
import "../lib/PhiPhiIslands.sol";
import "../lib/TrxTool.sol";

contract NumAlgo is TrxTool {
    using SafeMathLib for uint;
    uint256 internal constant trx = 1000000;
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
    //level 1 capital for extra liquidity
    uint internal growth_capital_x1 = 5;
    //level 2 capital for extra liquidity
    uint internal growth_capital_x2 = 10;
    //level 3 capital for extra liquidity
    uint internal growth_capital_x3 = 30;

    function _hardBonus(uint256 bonus, uint256 send, uint256 withd) internal {
        //day bonus limit
        bonusLimit = trx.mul(bonus);
        sendLimit = trx.mul(send);
        withdrawLimit = trx.mul(withd);
    }

    function _max_cap(uint level, bool finalizedcontract) internal pure returns (uint) {
        uint slot = 1;
        if (finalizedcontract) {
             slot = slots(level);
        } else {  
             slot = slot_testing(level);
        }
        uint level_cap = currentCapByLevel(level).div(slot);
        return trx.mul(level_cap);
    }

    function toggle_auto_price() internal returns (bool){
        auto_price_increase_mode = !auto_price_increase_mode;
        return auto_price_increase_mode;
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

    function getQueneLevel(uint value) public view returns (uint) {
        uint fixed_qlv1 = trx.mul(500);
        uint _qlevel12 = _level12.mul(growth_capital_x1).ceil(1).mul(trx);
        uint _qlevel22 = _level12.mul(growth_capital_x2).ceil(1).mul(trx);
        uint _qlevel32 = _level12.mul(growth_capital_x3).ceil(1).mul(trx);
        if (value < fixed_qlv1) {
            return 0;
        }
        if (value >= fixed_qlv1 && value <= _qlevel12) {
            return 1;
        }
        if (value > _qlevel12 && value <= _qlevel22) {
            return 2;
        }
        if (value > _qlevel22 && value <= _qlevel32) {
            return 3;
        }
        if (value > _qlevel32) {
            return 4;
        }
        return 0;
    }

    // unused reward factor
    function team_income_factor(uint direct, uint level_team) public pure returns (uint) {
        if (direct >= 20 && level_team >= 1000) {
            return 25;
        } else if (direct >= 15 && level_team >= 500) {
            return 15;
        } else if (direct >= 10 && level_team >= 100) {
            return 5;
        }
        return 0;
    }

    //input amount reward multiplier - daily interest
    function active_income_factor(uint d_level) public pure returns (uint) {
        if (d_level >= 15) {
            //2%
            return 30;
        } else if (d_level >= 8) {
            //1%
            return 25;
        } else if (d_level >= 3) {
            //0.7%
            return 20;
        } else if (d_level >= 1) {
            //0.5%
            return 15;
        } else {
            return 0;
        }
    }

    function activeBonusCap(uint level) internal pure returns(uint){
        if (level == 1) {
            return 18;
        } else if (level == 2) {
            return 20;
        } else if (level == 3) {
            return 24;
        } else if (level == 4) {
            return 28;
        } else {
            return 17;
        }
    }

    function slot_testing(uint level) internal pure returns (uint){
        if (level == 1) {
            return 4;
        } else if (level == 2) {
            return 3;
        } else if (level == 3) {
            return 2;
        } else if (level == 4) {
            return 1;
        } else {
            return 1;
        }
    }

    function slots(uint level) internal pure returns (uint){
        if (level == 1) {
            return 10;
        } else if (level == 2) {
            return 9;
        } else if (level == 3) {
            return 8;
        } else if (level == 4) {
            return 7;
        } else if (level == 5) {
            return 6;
        } else if (level == 6) {
            return 5;
        } else if (level == 7) {
            return 4;
        } else if (level == 8) {
            return 3;
        } else if (level == 9) {
            return 2;
        } else if (level == 10) {
            return 1;
        } else if (level == 11) {
            return 1;
        } else if (level == 12) {
            return 1;
        } else {
            return 10;
        }
    }

    function currentCapByLevel(uint level) internal pure returns (uint){

        if (level == 55) {
            return 1422135653;
        } else if (level == 54) {
            return 1093950502;
        } else if (level == 53) {
            return 841500386;
        } else if (level == 52) {
            return 647307989;
        } else if (level == 51) {
            return 497929222;
        } else if (level == 50) {
            return 383022479;
        } else if (level == 49) {
            return 294632676;
        } else if (level == 48) {
            return 226640520;
        } else if (level == 47) {
            return 174338861;
        } else if (level == 46) {
            return 134106816;
        } else if (level == 45) {
            return 103159089;
        } else if (level == 44) {
            return 79353145;
        } else if (level == 43) {
            return 61040881;
        } else if (level == 42) {
            return 46954524;
        } else if (level == 41) {
            return 36118864;
        } else if (level == 40) {
            return 27783742;
        } else if (level == 39) {
            return 21372109;
        } else if (level == 38) {
            return 16440084;
        } else if (level == 37) {
            return 12646218;
        } else if (level == 36) {
            return 9727860;
        } else if (level == 35) {
            return 7482969;
        } else if (level == 34) {
            return 5756130;
        } else if (level == 33) {
            return 4427792;
        } else if (level == 32) {
            return 3405994;
        } else if (level == 31) {
            return 2619995;
        } else if (level == 30) {
            return 2015381;
        } else if (level == 29) {
            return 1550293;
        } else if (level == 28) {
            return 1192533;
        } else if (level == 27) {
            return 917333;
        } else if (level == 26) {
            return 705641;
        } else if (level == 25) {
            return 542800;
        } else if (level == 24) {
            return 417539;
        } else if (level == 23) {
            return 321183;
        } else if (level == 22) {
            return 247064;
        } else if (level == 21) {
            return 190049;
        } else if (level == 20) {
            return 146192;
        } else if (level == 19) {
            return 112455;
        } else if (level == 18) {
            return 86504;
        } else if (level == 17) {
            return 66541;
        } else if (level == 16) {
            return 51185;
        } else if (level == 15) {
            return 39373;
        } else if (level == 14) {
            return 30287;
        } else if (level == 13) {
            return 23298;
        } else if (level == 12) {
            return 17921;
        } else if (level == 11) {
            return 13785;
        } else if (level == 10) {
            return 10604;
        } else if (level == 9) {
            return 8157;
        } else if (level == 8) {
            return 6274;
        } else if (level == 7) {
            return 4826;
        } else if (level == 6) {
            return 3712;
        } else if (level == 5) {
            return 2856;
        } else if (level == 4) {
            return 2197;
        } else if (level == 3) {
            return 1690;
        } else if (level == 2) {
            return 1300;
        } else if (level == 1) {
            return 1000;
        }

        return 0;
    }

    // base on the investment alot that determines the level of amount
    function tokyoParis(uint amount) internal pure returns (uint[4] memory levelDelta){
        uint t = amount.div(trx).ceil(1);
        uint lv = 0;
        uint topped = 0;

        if (t >= 6162584499) {
            lv = 55;
            topped = 6162584499;
        } else if (t >= 4740448845) {
            lv = 54;
            topped = 4740448845;
        } else if (t >= 3646498342) {
            lv = 53;
            topped = 3646498342;
        } else if (t >= 2804997956) {
            lv = 52;
            topped = 2804997956;
        } else if (t >= 2157689966) {
            lv = 51;
            topped = 2157689966;
        } else if (t >= 1659760743) {
            lv = 50;
            topped = 1659760743;
        } else if (t >= 1276738264) {
            lv = 49;
            topped = 1276738264;
        } else if (t >= 982105587) {
            lv = 48;
            topped = 982105587;
        } else if (t >= 755465067) {
            lv = 47;
            topped = 755465067;
        } else if (t >= 581126205) {
            lv = 46;
            topped = 581126205;
        } else if (t >= 447019389) {
            lv = 45;
            topped = 447019389;
        } else if (t >= 343860299) {
            lv = 44;
            topped = 343860299;
        } else if (t >= 264507153) {
            lv = 43;
            topped = 264507153;
        } else if (t >= 203466271) {
            lv = 42;
            topped = 203466271;
        } else if (t >= 156511747) {
            lv = 41;
            topped = 156511747;
        } else if (t >= 120392882) {
            lv = 40;
            topped = 120392882;
        } else if (t >= 92609140) {
            lv = 39;
            topped = 92609140;
        } else if (t >= 71237031) {
            lv = 38;
            topped = 71237031;
        } else if (t >= 54796947) {
            lv = 37;
            topped = 54796947;
        } else if (t >= 42150728) {
            lv = 36;
            topped = 42150728;
        } else if (t >= 32422868) {
            lv = 35;
            topped = 32422868;
        } else if (t >= 24939898) {
            lv = 34;
            topped = 24939898;
        } else if (t >= 19183768) {
            lv = 33;
            topped = 19183768;
        } else if (t >= 14755975) {
            lv = 32;
            topped = 14755975;
        } else if (t >= 11349981) {
            lv = 31;
            topped = 11349981;
        } else if (t >= 8729985) {
            lv = 30;
            topped = 8729985;
        } else if (t >= 6714604) {
            lv = 29;
            topped = 6714604;
        } else if (t >= 5164310) {
            lv = 28;
            topped = 5164310;
        } else if (t >= 3971777) {
            lv = 27;
            topped = 3971777;
        } else if (t >= 3054444) {
            lv = 26;
            topped = 3054444;
        } else if (t >= 2348803) {
            lv = 25;
            topped = 2348803;
        } else if (t >= 1806002) {
            lv = 24;
            topped = 1806002;
        } else if (t >= 1388463) {
            lv = 23;
            topped = 1388463;
        } else if (t >= 1067279) {
            lv = 22;
            topped = 1067279;
        } else if (t >= 820215) {
            lv = 21;
            topped = 820215;
        } else if (t >= 630165) {
            lv = 20;
            topped = 630165;
        } else if (t >= 483973) {
            lv = 19;
            topped = 483973;
        } else if (t >= 371518) {
            lv = 18;
            topped = 371518;
        } else if (t >= 285013) {
            lv = 17;
            topped = 285013;
        } else if (t >= 218472) {
            lv = 16;
            topped = 218472;
        } else if (t >= 167286) {
            lv = 15;
            topped = 167286;
        } else if (t >= 127912) {
            lv = 14;
            topped = 127912;
        } else if (t >= 97625) {
            lv = 13;
            topped = 97625;
        } else if (t >= 74326) {
            lv = 12;
            topped = 74326;
        } else if (t >= 56405) {
            lv = 11;
            topped = 56405;
        } else if (t >= 42619) {
            lv = 10;
            topped = 42619;
        } else if (t >= 32014) {
            lv = 9;
            topped = 32014;
        } else if (t >= 23857) {
            lv = 8;
            topped = 23857;
        } else if (t >= 17582) {
            lv = 7;
            topped = 17582;
        } else if (t >= 12756) {
            lv = 6;
            topped = 12756;
        } else if (t >= 9043) {
            lv = 5;
            topped = 9043;
        } else if (t >= 6187) {
            lv = 4;
            topped = 6187;
        } else if (t >= 3990) {
            lv = 3;
            topped = 3990;
        } else if (t >= 2300) {
            lv = 2;
            topped = 2300;
        } else if (t >= 1000) {
            lv = 1;
            topped = 1000;
        }

        uint c_level = lv.add(1);
        uint delta_x = amount.sub(trx.mul(topped));
        uint level_cap = currentCapByLevel(c_level);
        //the progression level
        levelDelta[0] = c_level;
        //the current funding in this round
        levelDelta[1] = delta_x;
        //the level funding limit
        levelDelta[2] = level_cap;
        //the current round completion percentage
        levelDelta[3] = delta_x.mul(100).div(trx.mul(level_cap));
        return levelDelta;
    }

    function vasFunnel(uint amount) internal pure returns (uint){
        uint t = amount.div(trx).ceil(1);
        uint r = 1;
        if (t > 0){
            r = t.div(2771).mul(1000);
        }
        return r;
    }

       //the algo for finding the rose token
    function liquidityInterest(uint line_amount, uint sum_acc, uint liquidity_pool, uint total_consume) internal pure returns (uint){

        uint p1 = line_amount
        // proportion by line amount
        .mul(line_amount).div(sum_acc)
        // the less outstanding the less can be minted.
        .mul(line_amount).div(liquidity_pool);

        uint p2 = p1
        //additional vas funnel factor
        .div(vasFunnel(total_consume));

        return p1.add(p2);
    }

    function vestMining(uint liquidity_pool, uint line_amount)internal pure returns(uint){
        uint p1 = line_amount
        // the less outstanding the less can be minted.
        .mul(line_amount).div(liquidity_pool);
        return p1;
    }
    

    function bonusReserveHorizonal(uint freeeze, uint total_children_nodes) internal pure returns (uint){
        uint txcd = freeeze.mul(159).div(1000).div(total_children_nodes);
        return txcd;
    }

    function bonusVertical(uint freeze) internal pure returns (uint){
        uint amt = freeze.mul(1).div(100);
        return amt;
    }

    function compareStr(string memory src, string memory src_compared) public pure returns (bool) {
        if (keccak256(abi.encodePacked(src)) == keccak256(abi.encodePacked(src_compared))) {
            return true;
        }
        return false;
    }
}