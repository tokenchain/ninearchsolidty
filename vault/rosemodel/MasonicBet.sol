pragma solidity ^0.4.0;

import "./PhiPhiIslands.sol";
import "./ClashAlgo.sol";
import "../lib/SafeMathLib.sol";

contract MasonicBet is PhiPhiIslands, ClashAlgo {
    using SafeMathLib for *;
    uint trx = 1000000; //1 trx
    // ===============
    // BASE
    // ===============
    string public name;                 //名称
    string public symbol;               //token简称
    uint32 internal rate;               //门票汇率
    uint32 internal consume;            //门票消耗
    uint256 internal totalConsume;      //门票总消耗
    uint256 internal bigJackpot;        //大奖池
    uint256 internal smallJackpot;      //小奖池
    uint256 public consumeRule;         //减半规则
    uint256 internal lastOperationTime; //revealTime
    uint256 internal operationInterv;   //revealTime
    uint256 internal holdBalance;       //holding balance

    mapping(uint256 => uint256) public blockNumberQueue;
    mapping(uint256 => uint256) public amountQueue;
    mapping(uint256 => bytes16) public idQueue;
    mapping(uint256 => bytes6) public betQueue;
    mapping(uint256 => uint) public guessList;
    mapping(uint256 => address) public gamerQueue;

    uint256 internal constant LOOP_HR = 24 hours;
    uint256 internal constant CYCLE_LOOP = 7;
    uint256 internal constant MIN_BET = 0.01 ether;
    uint256 internal constant MIN_INVEST = 100 ether;
    uint256 internal constant MAX_INVEST = 100000000 ether;
    uint256 internal constant PRECISION = 1 ether;
    uint256 internal constant JACKPOT_PERCENT = 1;
    uint256 internal constant HOUSE_EDGE = 30;

    /* this is the start of the coin */
    struct Bet {
        uint256 blockNumber;
        uint256 amount;
        bytes16 id;
        bytes6 bet;
        uint guess;
        address gamer;
    }

    event PayoutBet (
        uint256 amount,
        bytes16 id,
        address gamer
    );

    event RefundBet (
        uint256 amount,
        bytes16 id,
        address gamer
    );


    function MasonicBet(){

    }

    function getSystemInfo() external returns (uint[9] infopack, string coin_name, string sym){
        coin_name = name;
        sym = symbol;
        infopack[0] = bigJackpot;
        infopack[1] = smallJackpot;
        infopack[2] = lastOperationTime;
        infopack[3] = operationInterv;
        infopack[4] = consumeRule;
        infopack[5] = totalConsume;
        infopack[6] = consume;
        infopack[7] = rate;
        infopack[8] = holdBalance;
        infopack[9] = getLength();
        return infopack;
    }

    function placeBet(bytes22 params, uint amount_sun, uint guess) public {
        require(guess >= 0 && guess <= 1, "out of range in guess");
        require(bytes16(params) != 0, "Id should not be 0");
        bytes16 id = bytes16(params);
        bytes6 bet = bytes6(params << 128);

        uint256 coefficient;
        uint8 markedCount;
        uint256 holdAmount;
        uint256 jackpotFee = amount_sun * JACKPOT_PERCENT * PRECISION / 100 / PRECISION;
        uint256 houseEdgeFee = amount_sun * HOUSE_EDGE * PRECISION / 100 / PRECISION;
        uint256 betAmount = amount_sun - jackpotFee - houseEdgeFee;

        (coefficient, markedCount, holdAmount) = coefficienceMaker(betAmount, bet);
        uint256 mark1 = trx.mul(9000).mul(markedCount);
        uint256 mark2 = trx.mul(10).mul(markedCount);

        uint256 enter_money = amount_sun * (100 - JACKPOT_PERCENT - HOUSE_EDGE) * (coefficient * 8 - 15 * markedCount);
        require(enter_money <= mark1);


        uint256 enter_money_2 = amount_sun * (800 * coefficient - (JACKPOT_PERCENT + HOUSE_EDGE) * (coefficient * 8 + 15 * markedCount));
        require(enter_money_2 <= mark2 * (address(this).balance - holdBalance));

        holdBalance = holdBalance.add(holdAmount);
        enqueue(block.number, betAmount, id, bet, msg.sender, guess);
    }

    function setRate(uint32 _rate) public onlyWhitelistAdmin {
        rate = _rate;
    }

    function setJackpot(uint256 _value) public onlyWhitelistAdmin {
        uint256 jackpotSum = _value;
        uint256 p1 = jackpotSum.mul(7).div(10);
        bigJackpot = bigJackpot.add(p1);
        uint256 p2 = jackpotSum.mul(3).div(10);
        smallJackpot = smallJackpot.add(p2);
    }

    function revealBlock() public onlyWhitelistAdmin {
        require(now.sub(lastOperationTime) > operationInterv, "operation too fast");
        settleBets();
        lastOperationTime = now;
    }

    function getLength() internal view returns (uint256) {
        return 1 + last - first;
    }

    function settleBets() private {
        //require(last >= first, "out of range in bet queue");
        if (first > last) return;
        uint256 i = 0;
        uint256 length = getLength();
        length = length > 20 ? 20 : length;
        // Transaction[] memory transactions = new Transaction[](length);
        // Superprize[] memory superprizes = new Superprize[](length);
        // uint256 balance = address(this).balance - holdBalance;
        for (; i < length; i++) {
            if (blockNumberQueue[first] >= block.number) {
                length = i;
                break;
            } else {
                Bet memory bet = dequeue();
                uint256 coefficient = 0;
                uint8 markedCount = 0;
                uint256 holdAmount = 0;
                //unlock the balance amount
                (coefficient, markedCount, holdAmount) = coefficienceMaker(bet.amount, bet.bet);
                holdBalance = holdBalance.sub(holdAmount);

                if (bet.blockNumber < block.number - 256) {
                    emit RefundBet(bet.amount, bet.id, bet.gamer);
                } else {
                    bytes32 blockHash = blockhash(bet.blockNumber);
                    uint256 hashNum = uint256(blockHash);
                    uint256 lastb = (hashNum * 2 ** 252) / (2 ** 252);
                    uint256 payoutAmount = 0;
                    if (lastb <= 10) {
                        if (lastb % 2 == 0) {
                            if (bet.guess == 0) {
                                payoutAmount = ticketRelease(bet.amount, 110, bet.gamer);
                            } else {
                                payoutAmount = ticketRelease(bet.amount, 90, bet.gamer);
                            }
                        } else {
                            if (bet.guess == 1) {
                                payoutAmount = ticketRelease(bet.amount, 110, bet.gamer);
                            } else {
                                payoutAmount = ticketRelease(bet.amount, 90, bet.gamer);
                            }
                        }
                    } else {
                        payoutAmount = ticketRelease(bet.amount, 90, bet.gamer);
                    }
                    totalConsume = totalConsume.add(payoutAmount);
                    emit PayoutBet(payoutAmount, bet.id, bet.gamer);
                }
            }
        }
    }

    function ticketRelease(uint payment, uint clash_result, address buyer) internal returns (uint256){
        uint e = payment.div(PRECISION);
        uint rrate = rate.div(vasFunnel(totalConsume));
        e = e.mul(rrate).mul(clash_result).div(100);
        require(balances[owner] >= e, "mined out");
        balances[owner] -= e;
        balances[buyer] += e;
        emit Transfer(owner, buyer, e);
        return e;
    }


    function enqueue(uint256 blockNumber, uint256 amount, bytes16 id, bytes6 bet, address gamer, uint guess) internal {
        last += 1;
        blockNumberQueue[last] = blockNumber;
        amountQueue[last] = amount;
        idQueue[last] = id;
        betQueue[last] = bet;
        gamerQueue[last] = gamer;
        guessList[last] = guess;
    }

    function dequeue() internal returns (Bet memory bet) {
        require(last >= first);
        bet = Bet(blockNumberQueue[first], amountQueue[first], idQueue[first], betQueue[first], guessList[first], gamerQueue[first]);
        delete blockNumberQueue[first];
        delete amountQueue[first];
        delete idQueue[first];
        delete betQueue[first];
        delete gamerQueue[first];
        delete guessList[first];
        if (first == last) {
            first = 2;
            last = 1;
        } else {
            first += 1;
        }
    }


    //  emit ClockTower(_msgSender(), address(block.coinbase), now, block.number);
}
