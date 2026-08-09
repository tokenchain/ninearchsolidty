pragma solidity ^0.5.16;

import "../lib/SafeMathLib.sol";
/**

Fees handling and distributions

*/
contract Mississauga {
    event AmendedFees(uint[7] fees);
    using SafeMathLib for uint;
    //div 1000
    uint private v1 = 30;
    uint private v2 = 20;
    uint private v3 = 10;
    uint private service = 5;
    uint private swap_service = 5;
    uint private grant_pot = 2;
    uint constant trx = 1000000; //1 trx
    uint private par = 200 * trx;

    uint internal takeoutFee = 65;


    function setPar(uint f) internal {
        require((f >= 10 && f <= 1000), "f is not standard values");
        par = f * trx;
        new_amendment();
    }

    function new_amendment() private {
        uint[7] memory data;
        data[0] = v1;
        data[1] = v2;
        data[2] = v3;
        data[3] = service;
        data[4] = swap_service;
        data[5] = grant_pot;
        data[6] = takeoutFee;
        emit AmendedFees(data);
    }

    function setAdminFee(uint a, uint b, uint c) internal {
        grant_pot = a;
        service = b;
        takeoutFee = c;
        new_amendment();
    }
    

    function positiveBalance(uint256 balance, uint256 prizeBalance) internal pure returns (bool) {
        return balance > prizeBalance;
    }

    function ensure_money_sendable(uint256 send_money, uint256 balance, uint256 prizeBalance) internal pure returns (bool) {
        uint256 balance_actual = balance.sub(prizeBalance);
        return send_money < balance_actual;
    }
    //when ensure_money_sendable is true
    function residual_cover(uint256 balance, uint256 prizeBalance) internal pure returns (uint256) {
        return balance.sub(prizeBalance);
    }

    function basic_balance_reqs(uint a, uint b) internal view returns (bool){
        return a >= par && b >= par;
    }

    function distribute_diamonds(uint balance) public view returns (uint, uint, uint){
        uint a = balance.mul(v1).div(1000);
        uint b = balance.mul(v2).div(1000);
        uint c = balance.mul(v3).div(1000);
        return (a, b, c);
    }

    function faucet_pool_split(uint amount) internal view returns (uint, uint){
        uint a = amount.mul(grant_pot).div(100);
        uint b = amount.mul(service).div(100);
        if (a < trx) {
            a = 0;
        }
        if (b < trx) {
            b = 0;
        }
        return (a, b);
    }

    function exchange_handling_split(uint amount) internal view returns (uint, uint){
        uint a = amount.mul(swap_service).div(100);
        uint b = amount.sub(a);
        return (a, b);
    }
}