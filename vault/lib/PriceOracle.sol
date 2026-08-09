pragma solidity ^0.5.16;

import "../lib/SafeMathLib.sol";

contract PriceOracle {
    using SafeMathLib for uint256;

    event PriceUpdate (
        string marketCap,
        string price,
        string vol24Hr,
        string perChange1H,
        string perChange1D,
        string perChange7D,
        string pair
    );

    address public oracleTokenAddress;
    uint256 internal priceDecimal;
    uint256 internal price;

    function setOracleAddress(address _oracleAddress) public {
        oracleTokenAddress = _oracleAddress;
    }

    function setPriceDecimal(uint256 dec) public {
        priceDecimal = dec;
    }

    function getRate() external returns (uint256[2] rateInfo, address token){
        rateInfo[0] = price;
        rateInfo[1] = priceDecimal;
        return (rateInfo, oracleTokenAddress);
    }

    // TOKEN / USDT
    function updatePrice(
        string marketCap,
        string price,
        string vol24Hr,
        string perChange1H,
        string perChange1D,
        string perChange7D,
        string pair
    )

    internal {
        price = price;
        emit PriceUpdate(
            marketCap,
            price,
            vol24Hr,
            perChange1H,
            perChange1D,
            perChange7D,
            pair
        );
    }
    // TOKEN amount = USDt amount * rate
    function applyRate(uint256 amount) internal returns (uint256 tokenFinalAmount){
        tokenFinalAmount = amount.mul(price).div(priceDecimal);
    }
}