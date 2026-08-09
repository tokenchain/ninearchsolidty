pragma solidity ^0.6.12;

import "../vendor/v0.6/ReentrancyGuard.sol";
import "../vendor/v0.6/Address.sol";
import "../vendor/v0.6/RoleIsland.sol";
import "../vendor/v0.6/ERC20.sol";
import "../vendor/v0.6/Mintable.sol";

interface IArch {
    function getAddressByID(uint gameID, uint uid) external view returns (address);
}

interface IMinting {
    function mint(address gameID, uint256 amount) external returns (bool);
}

contract DeadPeopleTransfer {
    address reflectTo;
    address tokenMinting;
    //now it is done
    constructor(address _reflect, address _token){
        reflectTo = _reflect;
        tokenMinting = _token;
    }
    // round game =>
    mapping(uint => mapping(uint => bool)) refunders;
    // round game =>
    mapping(uint => mapping(uint => bool)) rip_1;
    // round game =>
    mapping(uint => mapping(uint => bool)) rip_2;
    // round game / uid / issued token amount
    mapping(uint => mapping(uint => uint256)) redemptions;

    uint256 public redemption_amount = 100 * 10 ** 18;


    //todo: needs to recheck for the progress.
    function declareEnd(uint round_game, uint[] ref, uint[] rip1, uint[] rip2) public {
        require(msg.sender == reflectTo, "ER:: not auth");

        for (uint f = 0; f < ref.length; f++) {
            refunders[round_game][ref[f]] = true;
        }

        for (uint f = 0; f < rip1.length; f++) {
            rip_1[round_game][rip1[f]] = true;
        }


        for (uint f = 0; f < rip2.length; f++) {
            rip_2[round_game][rip2[f]] = true;
        }

        // refunders[round_game] = ref;
        // rip_1[round_game] = rip_1;
        // rip_2[round_game] = rip_2;
    }


    function takeRedemptionX(uint gameID, uint uid) public {
        address recipient = IArch(reflectTo).getAddressByID(gameID, q);
        if (q == 0) {
            return;
        }

        require(redemptions[gameID][uid] == 0, "have already issued");
        require(rip_1[gameID][uid] || rip_2[gameID][uid], "ERR: you cannot claim this");

        bool result = IMinting(tokenMinting).mint(recipient, redemption_amount);
        if (!result) {
            return;
        }
    }


}
