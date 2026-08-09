pragma solidity ^0.5.16;
import "../lib/AddressPayable.sol";
import "../lib/SafeMathLib.sol";

contract TrxTool {
    using SafeMathLib for *;
    uint256 constant trx = 1000000; //1 trx

    using AddressPayable for address;

    function sendMoneyToUser(address receivable, uint money) internal {
        if (money > 0) {
            receivable.makePayable().transfer(money);
        }
    }

    function compareStr(string memory src, string memory src_compared) public pure returns (bool) {
        if (keccak256(abi.encodePacked(src)) == keccak256(abi.encodePacked(src_compared))) {
            return true;
        }
        return false;
    }

    function TrxHexToAddress(uint256 f) internal pure returns (address) {
        return address(uint256(f));
    }

    function validate_input_trx(uint trx_amount) internal pure returns (bool){
        return trx_amount >= trx;
    }

    function validate_integer_trx(uint trx_amount) internal pure returns (bool){
        return trx_amount == trx_amount.div(trx).mul(trx);
    }


    function validate_invitation_code(string memory code) internal pure returns (bool){
        return !compareStr(code, "") && bytes(code).length == 5;
    }

    function _msgSenderReceivable() internal view returns (address) {
        return address(uint160(msg.sender));
    }

}