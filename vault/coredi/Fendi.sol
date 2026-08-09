pragma solidity ^0.5.16;

import "../openzeppelin-solidity/token/ERC20/ERC20.sol";
import "../openzeppelin-solidity/token/ERC20/ERC20Detailed.sol";
import "../openzeppelin-solidity/access/roles/MinterRole.sol";

/**
 * @title RoseToken
 * @dev Very simple ERC20 Token example, where all tokens are pre-assigned to the creator.
 * Note they can later distribute these tokens as they wish using `transfer` and other
 * `ERC20` functions.
 */
contract Fendi is ERC20, ERC20Detailed, MinterRole {
    uint256 private _cap;

    /**
     * @dev Constructor that gives msg.sender all of existing tokens.
     */
    constructor () public ERC20Detailed("CryptoFendi", "FENDI", 6) {
        _cap = 230000 * (10 ** uint256(decimals));
    }

    /**
     * @dev Returns the cap on the token's total supply.
     */
    function cap() external view returns (uint256) {
        return _cap;
    }

    /**
    * @dev See {ERC20-_mint}.
    *
    * Requirements:
    *
    * - the caller must have the {MinterRole}.
    */
    function mint(address account, uint256 amount) external onlyMinter returns (bool) {
        if (totalSupply().add(amount) <= _cap) {
            _mint(account, amount);
            return true;
        }
        return false;
    }

    /**
       * @dev Destroys `amount` tokens from the caller.
       *
       * See {ERC20-_burn}.
       */
    function burn(uint256 amount) external {
        _burn(_msgSender(), amount);
    }

    /**
     * @dev See {ERC20-_burnFrom}.
     */
    function burnFrom(address account, uint256 amount) external {
        _burnFrom(account, amount);
    }
}

