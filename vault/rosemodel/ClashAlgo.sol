pragma solidity ^0.4.0;

contract ClashAlgo {

    function vasFunnel(uint t) internal pure returns (uint){
        uint r = 1;
        if (t >= 1000000) {
            r = 2;
        } else if (t >= 1500000) {
            r = 4;
        } else if (t >= 2000000) {
            r = 8;
        } else if (t >= 2500000) {
            r = 16;
        } else if (t >= 3000000) {
            r = 32;
        } else if (t >= 3500000) {
            r = 64;
        } else if (t >= 5000000) {
            r = 128;
        }
        return r;
    }

    function coefficienceMaker(uint256 amount, bytes6 bet) internal pure returns (uint256 coefficient, uint8 markedCount, uint256 holdAmount) {
        coefficient = 0;
        markedCount = 0;
        for (uint8 i = 0; i < bet.length; i++) {
            if (bet[i] > 0x13)
                continue;
            markedCount++;
            if (bet[i] < 0x10) {
                coefficient += 30;
                continue;
            }
            if (bet[i] == 0x10) {
                coefficient += 5;
                continue;
            }
            if (bet[i] == 0x11) {
                coefficient += 3;
                continue;
            }
            if (bet[i] == 0x12) {
                coefficient += 6;
                continue;
            }
            if (bet[i] == 0x13) {
                coefficient += 6;
                continue;
            }
        }
        holdAmount = amount * coefficient * 8 / 15 / markedCount;
    }

}
