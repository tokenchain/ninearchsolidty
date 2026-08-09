pragma solidity ^0.5.16;
pragma experimental ABIEncoderV2;
import "../lib/AddressPayable.sol";
import "../lib/SafeMathLib.sol";
import "./MegaIsland.sol";
import "./Mississauga.sol";
import "../lib/PhiPhiIslands.sol";
import "./IMasonicCoal.sol";
import "./IMintToken.sol";
import "../lib/ReentrancyGuard.sol";
// contract improved by 2020 november
// the only TRON contract game coin
// project rox
contract CrptoMaze is MegaIsland, PhiPhiIslands, Mississauga, TrxTool, ReentrancyGuard, IMasonicCoal {

    using SafeMathLib for *;
    using AddressPayable for address;
    uint trx = 1000000; //1 trx
    address internal devAddr = address(0x41a5576e55542477ce999f2d3a8c242697b0fcf416);
    address internal provideReceivable = address(0x41a5576e55542477ce999f2d3a8c242697b0fcf416);
    IMintToken token;

    event ConfigLimitSet(uint a, uint b, uint c);
    event EndRound(uint a, uint b);
    event CloseDeal(address boss, address target, address buyer, uint commission);
    event OfferMade(address account, uint price);
    event OfferDelist(address account);
    event ConfigModeChange(uint mod_id);
    event EndTimeMining(address account, uint rose_units);
    event releaseNewFendi(address user, uint add);

    struct User {
        uint id;
        address userAddress;
        uint freeAmount;
        uint freezeAmount;
        uint lineAmount;
        //accumulative earnings from mgm invite
        uint inviteAmount;
        //accumulative earning from static income
        uint bonusAmount;
        //daily reward sum
        uint dayBonusAmount;
        uint dayMgmsAmount;
        uint dayRoseAmount;
        //accumulate invite earning saved.
        uint directAmountRetain;
        uint roseToken;
        uint level;
        uint lineLevel;
        uint liquidityLevel;
        uint resTime;
        uint investTimes;
        string inviteCode;
        string deViciCode;
        uint rewardIndex;
        uint lastRwTime;
        uint settleTime;
        uint[] childrenUserID;
        uint childrenCount;
    }

    struct UserExp {
        uint id;
        //the user account address
        address userAddress;
        //the invitation code to share
        string inviteCode;
        //the upline invitation code
        string deViciCode;
        //0: this user account is not for sale; 1: this user account for sale
        uint exchangeStatus;
        //0 receive, 1 stopped, 2 allow liquidity interest only
        uint status;
        // set swap sale value in eth full only use for the exchange
        uint askPrice;
    }

    struct ExchangeListing {
        address seller;
        uint price;
    }


    uint startTime;
    uint lastLineProcessTime;
    uint lineProcessedIndex = 0;
    uint lineStatus = 0; //0 - no need to enqueue orders, 1 - all orders are enqueued
    uint uid = 0;
    uint rid = 1;
    uint canImport = 1;
    uint canSetStartTime = 1;
    uint testing = 1;
    uint end_period = 1 days;
    uint travel_time = 12 minutes;
    uint withdraw_interval = 30 minutes;
    uint mature_circles = 5;
    uint256 roseRate;
    // consumed rose coin
    uint256 totalConsume = 0;

    mapping(uint => uint) rInvestCount;
    mapping(uint => uint) rInvestMoney;
    mapping(uint => uint) rGrand;
    mapping(uint => uint) rLiquidPool;
    mapping(uint => uint[]) rLineMap;
    mapping(uint => mapping(address => User)) rUserMapping;
    mapping(address => UserExp) userMapping;
    mapping(string => address) addressMapping; // the invite code for this address
    mapping(uint => address) indexMapping;

    modifier isHuman() {
        address dezh = _msgSender();
        uint codeLength;
        assembly {codeLength := extcodesize(dezh)}
        require(codeLength == 0, "sorry humans only");
        require(tx.origin == _msgSender(), "sorry, humans only");
        _;
    }

    constructor () public {
    }

    function() external payable {
    }


    // select the person for each time frame interval
    // release key to the last 2 percent of players
    // for each 1 hour
    function election() external onlyWhitelistAdmin {
        require(isCritical(), "not-dangerous");
        uint lined = rLineMap[rid].length;
        uint lastTenPercentPeopleCount = lined.sub(lined.mul(2).div(100).ceil(1));
        for (uint i = lined; i > lastTenPercentPeopleCount; i--) {

            uint userid = rLineMap[rid][i];
            address addressTarget = indexMapping[userid];
            User memory user_pu = rUserMapping[rid][addressTarget];

            if (user_pu.liquidityLevel == 1) {
                mintRose(addressTarget, 100000);
            }
            if (user_pu.liquidityLevel == 2) {
                mintRose(addressTarget, 200000);
            }
            if (user_pu.liquidityLevel == 3) {
                mintRose(addressTarget, 1000000);
            }
            if (user_pu.liquidityLevel == 4) {
                mintRose(addressTarget, 10000000);
            }
        }
    }

    function getTokenPriceLevel() public view returns (uint){
        return vasFunnel(totalConsume);
    }

    function isCritical() private view returns (bool){
        uint money_level = address(this).balance.div(rInvestMoney[rid]).mul(1000).ceil(1);
        uint level_critical = 50;
        return money_level <= level_critical;
    }

    function isTokenReady() private view returns (bool){
        return address(token) != address(0);
    }
    //will be 5 decimal
    function setRate(uint256 _roseRate) public onlyWhitelistAdmin {
        require(roseRate > 0, "invalidate rate");
        roseRate = _roseRate;
    }

    function mintRose(address recipient, uint q) private nonReentrant returns (bool){
        if (q == 0 || !isTokenReady()) {
            return false;
        }
        bool result = token.mint(recipient, q);
        if (!result) {
            return false;
        }
        User storage user_pu = rUserMapping[rid][recipient];
        user_pu.roseToken = user_pu.roseToken.add(q);
        totalConsume = totalConsume.add(q);
        emit releaseNewFendi(recipient, q);
        return true;
    }

    function setMiningToken(address addr) external onlyWhitelistAdmin {
        require(addr.isContract(), "not a contract");
        token = IMintToken(addr);
        emit ConfigModeChange(7);
    }

    function declareIncreaseMemberCaptureLimit(uint c) external onlyWhitelistAdmin {
        _setIncreaseMemberCaptureLimit(c);
        emit ConfigModeChange(6);
    }

    //hard reset on the user status base
    function ginza(address addr, uint status) external onlyWhitelistAdmin {
        //0 receive, 1 stopped, 2 change index
        require(status == 0 || status == 1 || status == 2, "bad parameter status");
        UserExp storage _us = userMapping[addr];
        //  User storage user = rUserMapping[rid][_msgSender()];
        //  require(_us.id != 0, "user not exist");
        _us.status = status;
        emit ConfigModeChange(1);
    }

    function canGoToVegas() public view returns (bool) {
        return startTime != 0 && now > startTime;
    }

    function isLine() private view returns (bool) {
        return lineStatus != 0;
    }

    function validate_invitation_code(string memory code) internal pure returns (bool){
        return !compareStr(code, "") && bytes(code).length == 5;
    }

    function validate_input_trx(uint trx_amount) internal view returns (bool){
        return trx_amount >= 1 * trx;
    }

    function validate_integer_trx(uint trx_amount) internal view returns (bool){
        return trx_amount == trx_amount.div(trx).mul(trx);
    }

    function _msgSenderReceivable() internal view returns (address) {
        return address(uint160(msg.sender));
    }

    function sum_account(User memory userData) private pure returns (uint256){
        return userData.freezeAmount.add(userData.freeAmount).add(userData.lineAmount);
    }

    function fcap_reached(User memory fcuser) private pure returns (bool){
        uint accumulative_prize = fcuser.directAmountRetain
        .add(fcuser.bonusAmount)
        .add(fcuser.inviteAmount);
        uint ceiling = fcuser.freezeAmount.mul(3);

        return accumulative_prize >= ceiling;
    }

    function cap_reached(User memory cruser) private pure returns (bool){
        uint accumulative_prize = cruser.directAmountRetain
        .add(cruser.bonusAmount)
        .add(cruser.inviteAmount);
        uint ceiling = cruser.freeAmount.mul(3);

        return accumulative_prize >= ceiling;
    }

    //enter the game and register user with code and invite code
    function vegas(string memory inviteCode, string memory deViciCode) public isHuman() payable {
        require(canGoToVegas(), "no, try");
        require(validate_input_trx(msg.value), "at least 1 trx or more");
        require(validate_integer_trx(msg.value), "trx is not integer");

        UserExp storage user_map = userMapping[_msgSender()];
        if (user_map.id == 0) {
            //new account only
            require(validate_invitation_code(inviteCode), "invalid invite code");
            address beCodeAddr = addressMapping[deViciCode];
            require(confirmInviteCode(deViciCode), "deViciCode not exist");
            require(beCodeAddr != _msgSender(), "beCodeAddr can't be self");
            require(!confirmInviteCode(inviteCode), "invite code is used");
            registerUserStatus(_msgSender(), inviteCode, deViciCode);
        }
        //immediate investment only
        uint investAmount = 0;
        //queued investment only
        uint lineAmount = 0;
        if (isLine()) {
            lineAmount = msg.value;
        } else {
            investAmount = msg.value;
        }

        if (!isLine()) {
            if (investAmount > _max_cap()) {
                lineAmount = investAmount.sub(_max_cap());
                investAmount = _max_cap();
            }
        }
        //current user
        User storage user = rUserMapping[rid][_msgSender()];
        if (user.id != 0) {
            //existing account
            require(user.freezeAmount.add(user.lineAmount) == 0, "only once invest");
        } else {
            //new account
            user.id = user_map.id;
            user.userAddress = _msgSender();
            user.inviteCode = user_map.inviteCode;
            user.deViciCode = user_map.deViciCode;
        }

        user.freezeAmount = investAmount;
        user.lineAmount = lineAmount;
        user.level = getLevel(investAmount);
        user.lineLevel = getNodeLevel(sum_account(user));
        user.liquidityLevel = getQueneLevel(lineAmount);

        rInvestCount[rid] = rInvestCount[rid].add(1);
        rInvestMoney[rid] = rInvestMoney[rid].add(msg.value);
        rLiquidPool[rid] = rLiquidPool[rid].add(lineAmount);
        checkNewMember();
        if (isLine()) {
            rLineMap[rid].push(user.id);
        } else {
            rLineMap[rid].push(user.id);
            serviceFee(msg.value);
            residualCalc(user.userAddress);
        }
    }


    //to see how much more that I can invest from this account address.
    function myMaxInvestmentLeft() public view returns (uint256){
        User memory user_data = rUserMapping[rid][_msgSender()];
        if (!canGoToVegas()) {
            return 0;
        }
        if (user_data.id > 0) {
            return uint256(_max_cap()).sub(sum_account(user_data));
        } else {
            return _max_cap();
        }
    }

    /**
        Starting up this game for importing the members
    */
    function importMember(address addr, string calldata inviteCode, string calldata deViciCode) external onlyWhitelistAdmin {
        require(canImport == 1, "import stopped");
        UserExp storage userBp = userMapping[addr];
        require(userBp.id == 0, "user already exists");
        require(!compareStr(inviteCode, ""), "empty invite code");
        if (uid != 0) {
            require(!compareStr(deViciCode, ""), "empty deViciCode");
        }
        address beCodeAddr = addressMapping[deViciCode];
        require(beCodeAddr != addr, "beCodeAddr can't be self");
        require(!confirmInviteCode(inviteCode), "invite code is used");
        registerUserStatus(addr, inviteCode, deViciCode);
    }

    event lineDepositMessage(uint content_id, uint amount);
    /*
        To start the deposit process
    */
    function linedeposit() public onlyWhitelistAdmin {
        require(isLine(), "current mod is not lined");
        require(canGoToVegas(), "not started");

        if (now.sub(lastLineProcessTime) <= travel_time) {
            return;
        }

        uint total_lines = rLineMap[rid].length;

        if (lineProcessedIndex > total_lines - 1) {
            return;
        }

        uint userid = rLineMap[rid][lineProcessedIndex];
        if (userid == 0) {
            lineProcessedIndex = lineProcessedIndex.add(1);
            return;
        }

        address lined_address = indexMapping[userid];
        User storage user = rUserMapping[rid][lined_address];

        if (user.freezeAmount > 0) {
            return;
        }

        uint investAmount = user.lineAmount;
        uint freezeAmount = 0;

        if (investAmount == 0) {
            return;
        }

        //queued amount conversion
        if (investAmount > _max_cap()) {
            freezeAmount = _max_cap();
            investAmount = investAmount.sub(_max_cap());
            reduceLiquidity(100, _max_cap());
        } else {
            freezeAmount = investAmount;
            investAmount = 0;
            reduceLiquidity(100, investAmount);
        }

        user.freezeAmount = freezeAmount;
        user.lineAmount = investAmount;
        user.level = getLevel(freezeAmount);
        user.lineLevel = getNodeLevel(sum_account(user));
        user.liquidityLevel = getQueneLevel(investAmount);

        //collection of fee
        serviceFee(sum_account(user));
        //making this in line
        residualCalc(lined_address);
        emit lineDepositMessage(lineProcessedIndex, freezeAmount);
        lineProcessedIndex = lineProcessedIndex.add(1);
        lastLineProcessTime = now;
    }

    //the algo for finding the rose token
    function liquidityInterest(User memory user) private view returns (uint){
        uint level = user.liquidityLevel;
        uint line_amount = user.lineAmount;
        uint sumAcc = sum_account(user);

        uint p1 = line_amount
        // proportion by line amount
        .mul(line_amount).div(sumAcc)
        // static income factor
        .mul(static_income_factor(level)).div(1000)
        // the less outstanding the less can be minted.
        .mul(line_amount).div(rLiquidPool[rid]);

        p1 = p1
        //additional vas funnel factor
        .div(vasFunnel(totalConsume));

        uint p3 = 0;
        // during maturity there is more in extra
        if (user.investTimes > mature_circles) {
            uint c1 = user.investTimes.sub(mature_circles);
            if (c1 > mature_circles) {
                c1 = mature_circles;
            }
            p3 = line_amount
            //acceleration
            .mul(c1).div(mature_circles)
            // line liquidity pool percentage
            .mul(line_amount).div(rLiquidPool[rid])
            // and vas funnel
            .div(vasFunnel(totalConsume))
            ;
        }

        return p1.add(p3);
    }

    function basicBonus(User memory bsuser) private pure returns (uint){
        uint sc = static_income_factor(bsuser.level);
        uint basic_bonus = bsuser.freezeAmount.mul(sc).div(1000);
        return basic_bonus;
    }

    function residualCalc(address target_address) private {
        User storage user = rUserMapping[rid][target_address];
        //first start of the calculations
        user.dayBonusAmount = basicBonus(user);
        user.dayMgmsAmount = 0;
        user.investTimes = 0;
        user.directAmountRetain = 0;

        UserExp storage useStatus = userMapping[target_address];
        useStatus.status = 0;
        //calculate the upline income
        string memory tmpReferrer = useStatus.deViciCode;
        if (compareStr(tmpReferrer, "")) {
            return;
        }

        address up = addressMapping[tmpReferrer];
        User storage up_user = rUserMapping[rid][up];
        if (up_user.id == 0) {
            return;
        }

        uint crystal_cap = 0;
        uint freeze_level = 0;
        // from the burn algo
        if (user.freezeAmount > up_user.freezeAmount) {
            crystal_cap = up_user.freezeAmount;
            freeze_level = up_user.level;
        } else {
            crystal_cap = user.freezeAmount;
            freeze_level = user.level;
        }

        uint direct_bonus = crystal_cap
        // direct node rate
        .mul(nodeReward(freeze_level)).div(100)
        // scale of freeze from the principle as whole
        .mul(user.freezeAmount).div(sum_account(user))
        // the maximum is 5% from the direct income
        .div(20)
        ;
        up_user.directAmountRetain = up_user.directAmountRetain.add(direct_bonus);
        travel_update(tmpReferrer);
    }

    function travel_update(string memory deViciCode) private {
        string memory tmpReferrer = deViciCode;
        for (uint i = 1; i <= 25; i++) {
            if (compareStr(tmpReferrer, "")) {
                break;
            }
            address tmpUserAddr = addressMapping[tmpReferrer];
            UserExp memory userins = userMapping[tmpUserAddr];
            User storage calUser = rUserMapping[rid][tmpUserAddr];
            calUser.dayMgmsAmount = calManagementAmount(calUser);
            tmpReferrer = userins.deViciCode;
        }
    }

    function calManagementAmount(User memory _user) internal view returns (uint){
        if (_user.level == 0) {
            return 0;
        } else if (_user.level == 1) {
            return getChildrenDynamic(_user.userAddress, _user.id, 1, 1, 0);
        } else if (_user.level == 2) {
            return getChildrenDynamic(_user.userAddress, _user.id, 1, 2, 0);
        } else if (_user.level == 3) {
            return getChildrenDynamic(_user.userAddress, _user.id, 1, 21, 0);
        } else if (_user.level == 4) {
            return getChildrenDynamic(_user.userAddress, _user.id, 1, 25, 0);
        } else {
            return 0;
        }
    }
    //take care the burn case.
    function burnLevel(uint childFreeze, uint myFreeze, uint level) private pure returns (uint staticReward){
        if (childFreeze >= myFreeze) {
            staticReward = myFreeze.mul(static_income_factor(level));
        } else {
            staticReward = childFreeze.mul(static_income_factor(level));
        }
        return staticReward;
    }

    function getChildrenDynamic(address _add, uint _par, uint generation, uint endGeneration, uint total) private view returns (uint){
        address userAddr = indexMapping[_par];
        User memory _user = rUserMapping[rid][userAddr];
        uint freeze = _user.freezeAmount;
        uint[] memory childrenIDs = _user.childrenUserID;
        uint myTotal = 0;
        address _address = _add;
        uint times = generation;
        uint nex_times = generation + 1;
        uint _end_gen = endGeneration;
        for (uint i = 0; i < childrenIDs.length; i ++) {
            // User memory _childUser = addressToUser[childrenIDs[i]];
            uint user_id = childrenIDs[i];
            address child_address = indexMapping[user_id];
            User memory child_user = rUserMapping[rid][child_address];
            uint child_user_freeze_amount = child_user.freezeAmount;

            uint rate = generation_multiplier_factory(_user.level, times);
            uint reward = burnLevel(child_user_freeze_amount, freeze, child_user.level);

            if (times < _end_gen) {
                myTotal = getChildrenDynamic(_address, user_id, nex_times, _end_gen, 0);
            }

            myTotal = myTotal.add(reward.mul(rate).div(100).div(1000));
        }
        return myTotal.add(total);
    }


    //settle the money from the investor principle withdrawal of the money form the bank
    function seattle() public isHuman() returns (bool){
        require(canGoToVegas(), "no try");
        User storage user = rUserMapping[rid][_msgSender()];
        require(user.id != 0, "user not exist");
        UserExp memory user_map = userMapping[_msgSender()];
        require(user_map.status == 1, "account is not matured");
        require(user_map.exchangeStatus == 0, "this account is for sales");

        uint sendMoney = 0;
        uint release_stage = 0;

        if (user.freeAmount > 0) {
            sendMoney = user.freeAmount.add(user.directAmountRetain);
            release_stage = 1;
        } else if (user.lineAmount > 0) {
            sendMoney = user.lineAmount;
            release_stage = 2;
        }

        if (cap_reached(user)) {
            user.bonusAmount = 0;
            user.inviteAmount = 0;
        }

        bool isEnough = false;
        uint pre_approved = 0;
        uint actual = 0;
        (isEnough, pre_approved) = isEnoughBalance(sendMoney);
        if (now.sub(user.settleTime) <= withdraw_interval) {
            return false;
        }
        if (pre_approved == 0 || !isEnough) {
            return false;
        }
        if (pre_approved >= withdrawLimit) {
            actual = withdrawLimit;
            if (release_stage == 1) {
                user.freeAmount = pre_approved.sub(withdrawLimit);
                user.directAmountRetain = 0;
            } else if (release_stage == 2) {
                user.lineAmount = pre_approved.sub(withdrawLimit);
            } else {
                actual = 0;
            }
        } else {
            actual = pre_approved;
            if (release_stage == 1) {
                user.freeAmount = 0;
                user.directAmountRetain = 0;
            } else if (release_stage == 2) {
                UserExp storage user_wmap = userMapping[_msgSender()];
                user.lineAmount = 0;
                //from status 1 to status 2
                user_wmap.status = 2;
            } else {
                actual = 0;
            }
        }
        user.settleTime = now;
        user.level = getLevel(user.freezeAmount);
        user.lineLevel = getNodeLevel(sum_account(user));
        user.liquidityLevel = getQueneLevel(user.lineAmount);

        sendMoneyToUser(_msgSenderReceivable(), actual);

        reduceLiquidity(user.lineAmount, actual);

        return true;
    }

    function reduceLiquidity(uint256 linedAmount, uint256 amount) private {
        if (rLiquidPool[rid] > amount && linedAmount > 0) {
            rLiquidPool[rid] = rLiquidPool[rid].sub(amount);
        }
    }

    function reinvestment() public isHuman() returns (bool){
        require(canGoToVegas(), "no try");
        UserExp memory user_map = userMapping[_msgSender()];
        require(user_map.id != 0, "user not exist");
        require(user_map.status == 1, "account is still under interest period or it is not matured");
        require(user_map.exchangeStatus == 0, "this account is for sales");

        User storage user = rUserMapping[rid][_msgSender()];

        uint investAmount = user.lineAmount.add(user.freeAmount).add(user.directAmountRetain);
        uint freezeAmount = 0;

        if (investAmount <= 0) {
            return false;
        }

        rLineMap[rid].push(user.id);
        rInvestMoney[rid] = rInvestMoney[rid].add(investAmount);

        if (fcap_reached(user)) {
            user.bonusAmount = 0;
            user.inviteAmount = 0;
        }

        if (isLine()) {
            user.freezeAmount = 0;
            user.directAmountRetain = 0;
            user.freeAmount = 0;
            user.lineAmount = investAmount;
            user.liquidityLevel = getQueneLevel(investAmount);
            return true;
        }

        //queued amount conversion
        if (investAmount > _max_cap()) {
            freezeAmount = _max_cap();
            investAmount = investAmount.sub(_max_cap());
        } else {
            freezeAmount = investAmount;
            investAmount = 0;
        }

        user.freeAmount = 0;
        user.freezeAmount = freezeAmount;
        user.lineAmount = investAmount;
        user.directAmountRetain = 0;

        user.level = getLevel(freezeAmount);
        user.lineLevel = getNodeLevel(sum_account(user));
        user.liquidityLevel = getQueneLevel(investAmount);

        user.dayBonusAmount = basicBonus(user);
        user.investTimes = 0;
        UserExp storage useStatus = userMapping[_msgSender()];
        useStatus.status = 0;
        return true;
    }

    //standard release each 12 hours and only 5 times
    function faucet(uint start, uint end) external onlyWhitelistAdmin returns (uint) {
        require(start >= 1, "invalid start index");
        if (end >= rInvestCount[rid]) {
            end = rInvestCount[rid];
        }
        for (uint i = start; i <= end; i++) {
            address userAddr = indexMapping[i];
            User storage user = rUserMapping[rid][userAddr];
            UserExp storage user_map = userMapping[userAddr];
            if (user.id == 0) {
                continue;
            }
            //check operation time interval
            if (now.sub(user.lastRwTime) <= travel_time) {
                continue;
            }
            //check user investment status where 1 is not allow to receive rewards and its stopped
            if (user_map.status == 1) {
                continue;
            }

            user.lastRwTime = now;

            uint approved_interest = 0;
            uint tempRoseDayBonusAmount = liquidityInterest(user);

            uint static_bonus = user.dayBonusAmount.mul(travel_time).div(1 days);
            uint active_income = user.dayMgmsAmount.mul(travel_time).div(1 days);
            uint liquidity_bonus = tempRoseDayBonusAmount.mul(travel_time).div(1 days);
            //limitation on this release
            uint release_bonus = bonusLimit.mul(travel_time).div(1 days);

            if (user.investTimes >= mature_circles) {
                // the release is over.
                user.freeAmount = user.freeAmount.add(user.freezeAmount);
                user.freezeAmount = 0;
                user.level = 0;

                if (user.liquidityLevel > 0) {
                    user_map.status = 2;
                } else {
                    user_map.status = 1;
                    user.dayBonusAmount = 0;
                    user.dayMgmsAmount = 0;
                }
            }

            if (user_map.status == 0) {
                //bonus release
                approved_interest = approved_interest.add(static_bonus);
                //record total bonus accumlative
                user.bonusAmount = user.bonusAmount.add(static_bonus);

                //active income
                approved_interest = approved_interest.add(active_income);
                //accumulate the invite amount - the management award
                user.inviteAmount = user.inviteAmount.add(active_income);
            } else if (user_map.status == 2) {
                // on change index, no extra income after maturity
            }

            if (fcap_reached(user)) {
                user_map.status = 1;
                user.rewardIndex = user.rewardIndex.add(1);
            }
            user.dayRoseAmount = tempRoseDayBonusAmount;
            user.investTimes = user.investTimes.add(1);
            //set the upper bounce of the send limit
            if (approved_interest >= release_bonus) {
                approved_interest = release_bonus;
            }

            bool isEnough = false;
            uint approvedSendTrx = 0;

            (isEnough, approvedSendTrx) = isEnoughBalance(approved_interest);

            if (approvedSendTrx > 0) {
                uint commission = approvedSendTrx.div(1000).mul(65);
                sendMoneyToUser(provideReceivable, commission);
                approvedSendTrx = approvedSendTrx.sub(commission);
                sendMoneyToUser(userAddr, approvedSendTrx);
            }

            bool result = mintRose(userAddr, liquidity_bonus);
            if (!result) {
                return 1;
            }
        }
        return 0;
    }

    function isEnoughBalance(uint sendMoney) private view returns (bool, uint){
        uint256 bal = address(this).balance;
        if (!ensure_money_sendable(sendMoney, bal, rGrand[rid])) {
            if (positiveBalance(bal, rGrand[rid])) {
                uint256 cover_amount = residual_cover(bal, rGrand[rid]);
                return (false, cover_amount);
            } else {
                return (false, 0);
            }
        } else {
            return (true, sendMoney);
        }
    }

    function serviceFee(uint amount) private returns (uint){
        uint grand_prize = 0;
        uint service_fee = 0;
        (grand_prize, service_fee) = faucet_pool_split(amount);
        rGrand[rid] = rGrand[rid].add(grand_prize);
        sendMoneyToUser(devAddr, service_fee);
        return grand_prize;
    }

    function sendMoneyToUser(address receivable, uint money) private {
        if (money > 0) {
            receivable.makePayable().transfer(money);
        }
    }

    function confirmInviteCode(string memory code) public view returns (bool) {
        address f = addressMapping[code];
        return uint(f) != 0;
    }

    function getUserAddressByCode(string memory code) public view returns (address) {
        require(isWhitelistAdmin(_msgSender()), "Permission denied");
        return addressMapping[code];
    }

    //Ikebukuro
    function registerUserStatus(address u, string memory inviteCode, string memory uplineCode) private {
        UserExp storage user_map = userMapping[u];
        address codeAddress = addressMapping[uplineCode];
        User storage upline_user = rUserMapping[rid][codeAddress];


        uid++;
        user_map.id = uid;
        user_map.userAddress = u;
        user_map.inviteCode = inviteCode;
        user_map.deViciCode = uplineCode;
        addressMapping[inviteCode] = u;
        indexMapping[uid] = u;
        upline_user.childrenUserID.push(uid);
        upline_user.childrenCount = upline_user.childrenUserID.length;

        if (uid <= 5) {
            rInvestCount[rid] = rInvestCount[rid].add(1);
        }
    }

    function priceLimits(uint256 a, uint256 b, uint256 c) external onlyWhitelistAdmin {
        require(a < b, "a needs to be less than b");
        require(b < c, "b needs to be less than c");
        hardPriceLevel(a, b, c);
    }

    function considerFees(uint a, uint b, uint c) external onlyWhitelistAdmin {
        require((a >= 0 && b >= 3 && a <= 10 && b <= 20), "not standard values");
        require(c < 500, "c is not in range");
        setAdminFee(a, b, c);
    }

    function capGrowthLevel(uint a, uint b, uint c) external onlyWhitelistAdmin {
        require(a < b, "a needs to be less than b");
        require(b < c, "b needs to be less than c");
        hardGrowthLevel(a, b, c);
    }

    function clockInfo() external onlyWhitelistAdmin view returns (
        uint _withdraw_interval,
        uint _travel_time,
        uint _end_period,
        uint _mature_circles,
        uint _testing,
        uint _canImport
    ){
        _withdraw_interval = withdraw_interval;
        _travel_time = travel_time;
        _end_period = end_period;
        _mature_circles = mature_circles;
        _testing = testing;
        _canImport = canImport;
    }

    function shenzhen() public view returns (uint[25] memory sysInfod) {
        uint sum_history = 0;
        for (uint k = rid; k > 0; k--) {
            sum_history = sum_history + rInvestMoney[k];
        }
        sysInfod[0] = rid;
        sysInfod[1] = uid;
        sysInfod[2] = startTime;
        sysInfod[3] = rInvestCount[rid];
        sysInfod[4] = rInvestMoney[rid];
        // sum history
        sysInfod[5] = sum_history;
        // bonus limit
        sysInfod[6] = bonusLimit;
        // send limit
        sysInfod[7] = sendLimit;
        // withdraw limit
        sysInfod[8] = withdrawLimit;
        // line yahoo
        sysInfod[9] = canImport;
        // is line now
        sysInfod[10] = lineStatus;
        // line count
        sysInfod[11] = rLineMap[rid].length;
        sysInfod[12] = canSetStartTime;
        sysInfod[13] = rGrand[rid];
        sysInfod[14] = lineProcessedIndex;
        // total consumed token
        sysInfod[15] = totalConsume;
        // liquidity pool
        sysInfod[16] = rLiquidPool[rid];
        // the member cap limit
        sysInfod[17] = member_cap_limit;
        // is token ready
        sysInfod[18] = isTokenReady() ? 1 : 0;
        // price auto increment
        sysInfod[19] = auto_price_increase_mode ? 1 : 0;
        // difficulty
        sysInfod[20] = vasFunnel(totalConsume);
        sysInfod[21] = growth_capital_x1;
        sysInfod[22] = growth_capital_x2;
        sysInfod[23] = growth_capital_x3;
        sysInfod[24] = roseRate;

        return sysInfod;
    }

    //the internal group of user information
    function getUserInfo(address member, uint roundId, UserExp memory status_data) internal view returns
    (uint[21] memory personal)
    {
        User memory user = rUserMapping[roundId][member];
        personal[0] = status_data.id;
        personal[1] = user.lineAmount;
        personal[2] = user.freeAmount;
        personal[3] = user.freezeAmount;
        personal[4] = user.inviteAmount;
        personal[5] = user.bonusAmount;
        personal[6] = user.roseToken;
        personal[7] = user.lineLevel;
        personal[8] = user.dayBonusAmount;
        personal[9] = user.rewardIndex;
        personal[10] = user.investTimes;
        personal[11] = user.level;
        personal[12] = user.liquidityLevel;
        personal[13] = user.lastRwTime;
        personal[14] = status_data.status;
        personal[15] = status_data.askPrice;
        personal[16] = status_data.exchangeStatus;
        //direct count
        personal[17] = user.childrenCount;
        personal[18] = user.directAmountRetain;
        personal[19] = user.dayMgmsAmount;
        personal[20] = user.dayRoseAmount;
        return personal;
    }

    function getManagementCount(uint userid, uint roundId) private view returns (uint){
        uint count = 0;
        address userMemberAddr = indexMapping[userid];
        User memory user = rUserMapping[roundId][userMemberAddr];
        count = count.add(user.childrenCount);

        if (count > 0) {
            for (uint i = 0; i < user.childrenCount; i++) {
                uint tmpcount = getManagementCount(user.childrenUserID[i], roundId);
                if (tmpcount > 0) {
                    count = count.add(tmpcount);
                }
            }
        }

        return count;
    }

    function getManagementCountAdmin(uint user_id, uint round_id) external onlyWhitelistAdmin view returns (uint) {
        return getManagementCount(user_id, round_id);
    }

    function getMyMgmCount(uint round_id) external view returns (uint){
        UserExp storage u = userMapping[_msgSender()];
        if (u.id > 0) {
            return getManagementCount(u.id, round_id);
        }
        return 0;
    }

    function getUserByAddress(address member, uint roundId) external view returns
    (uint[21] memory info, string memory inviteCode, string memory deViciCode)
    {
        require(isWhitelistAdmin(_msgSender()) || _msgSender() == member, "Permission denied for view user's privacy");
        uint rID = 0;
        if (roundId == 0) {
            rID = rid;
        }
        UserExp memory data_state = userMapping[member];
        info = getUserInfo(member, rID, data_state);
        return (info, data_state.inviteCode, data_state.deViciCode);
    }

    // switching line in mode 0 or 1
    function nagoya(uint line) external onlyWhitelistAdmin {
        require(line == 1 || line == 0, "invalid line switching code..");
        lineStatus = line;
        emit ConfigModeChange(2);
    }

    // query the user address by their ID
    function getUserAddressById(uint id) external onlyWhitelistAdmin view returns (address) {
        return indexMapping[id];
    }
    // query the user ID by round ID
    function getLineUserId(uint index, uint rouId) external onlyWhitelistAdmin view returns (uint) {
        require(index >= 1, "invalid index");
        uint rroundid = 0;
        if (rouId == 0) {
            rroundid = rid;
        }
        return rLineMap[rroundid][index];
    }

    //the investment will start after one day if it is successful
    function startNewRound() external onlyOwner {
        require(address(this).balance < trx, "contract balance must be lower than 1 trx");
        uint loop_length = rInvestCount[rid];
        uint total = 0;

        for (uint i = 0; i <= loop_length; i++) {
            address userAddr = indexMapping[i];
            UserExp memory data_state = userMapping[userAddr];
            if (data_state.id != 0 && data_state.exchangeStatus == 1) {
                total = total + 1;
            }
        }

        if (total == 0) {
            start_end_round();
        } else {
            require(false, "There are still accounts not being close by their deal.. ");
        }
    }

    function start_end_round() private {
        rid++;
        startTime = now.add(end_period).div(1 hours).mul(1 hours);
        canSetStartTime = 0;
        emit EndRound(rid, startTime);
    }

    function setLimit(uint bonus_trx_amount, uint send_trx_amount, uint withdraw_trx_amount) external onlyOwner {
        _hardBonus(bonus_trx_amount, send_trx_amount, withdraw_trx_amount);
        emit ConfigLimitSet(bonus_trx_amount, send_trx_amount, withdraw_trx_amount);
    }

    function bang(uint time) external onlyOwner {
        require(canSetStartTime == 1, "verydangerous, limited!");
        require(time > now, "no, verydangerous");
        startTime = time;
        canSetStartTime = 0;
    }

    function stopImport() external onlyWhitelistAdmin {
        canImport = 0;
        emit ConfigModeChange(3);
    }

    function kissAutoPriceAss() external onlyWhitelistAdmin {
        toggle_auto_price();
        emit ConfigModeChange(5);
    }

    function endTest() external onlyOwner {
        testing = 0;
    }
    /**

     12 hours = 720 minutes

     classic:
     withdraw_interval = 12
     travel_time = 720
     end_period = 1
     mature_circles = 5
     (12,720,1,5)

    **/
    function clockSetting(
        uint withdraw_interval_min,
        uint travel_time_min,
        uint end_period_day,
        uint mature_circles_int) external onlyOwner {
        withdraw_interval = withdraw_interval_min * 1 minutes;
        travel_time = travel_time_min * 1 minutes;
        end_period = end_period_day * 1 hours;
        mature_circles = mature_circles_int;
        emit ConfigModeChange(4);
    }

    function isBlueprint() external view returns (bool){
        return testing == 1;
    }

    function whatTime() external view returns (uint){
        return now;
    }

    // remove the contract and collected all the money..
    function contractInvalidate() public onlyWhitelistAdmin {
        require(testing == 1, "contract is finalized.");
        sendMoneyToUser(owner(), address(this).balance);
        selfdestruct(owner().makePayable());
    }

    // eat and ends the round
    function katana() public onlyWhitelistAdmin {
        sendMoneyToUser(_msgSender(), address(this).balance);
        start_end_round();
    }

    function treeShake(uint amount) public onlyWhitelistAdmin {
        if (address(this).balance > amount) {
            sendMoneyToUser(_msgSender(), amount);
            emit ConfigModeChange(8);
        }
    }

    function roseShake(uint amount) public onlyWhitelistAdmin returns (uint){
        if (!isTokenReady()) {
            // account is not for sales
            return 1;
        }
        uint256 token_amount = token.balanceOf(address(this));
        if (token_amount > amount) {
            token.transfer(_msgSenderReceivable(), amount);
        }
        return 0;

    }

    function forceFerrari(uint k) external onlyOwner {
        if (canImport == 1) {
            rGrand[rid] = k;
        }
    }

    //since the account is listed for sales, it should able to let other users to review the detail of the account
    function getAccountDataListed(address member, uint roundId) external view returns (uint[21] memory acc_info_ex) {
        UserExp storage data_state = userMapping[member];
        require(roundId >= 0, "round Id is not correct");
        require(data_state.id != 0, "account not exist");
        require(data_state.exchangeStatus == 1, "account is not offer for sales");
        acc_info_ex = getUserInfo(member, roundId, data_state);
        return acc_info_ex;
    }

    //exchange listing for all for sale account
    function getListing(uint round_id) external view returns (uint total, address[] memory accounts, uint[] memory prices){
        uint loop_length = rInvestCount[round_id];
        total = 0;
        for (uint i = 0; i <= loop_length; i++) {
            address userAddr = indexMapping[i];
            UserExp memory data_state = userMapping[userAddr];
            if (data_state.id != 0 && data_state.exchangeStatus == 1) {
                accounts[total] = userAddr;
                prices[total] = data_state.askPrice;
                total = total.add(1);
            }
        }

        return (total, accounts, prices);
    }

    //making offer to the buyer to purchase the current account with the deal X value to be considered.
    function makeOffer(uint sales_amount) external {
        address offer_account = _msgSender();
        UserExp storage status_user = userMapping[offer_account];
        require(status_user.id != 0, "account not exist");
        require(status_user.exchangeStatus != 1, "account is already for sales");
        // User storage user = rUserMapping[rid][offer_account];
        //to indicated this account is now listed on sales
        status_user.exchangeStatus = 1;
        //to list the price amount
        uint price = trx.mul(sales_amount);
        //price in trx.
        status_user.askPrice = price;
        emit OfferMade(offer_account, price);
    }

    //allow user to cancel their offer
    function cancelOffer() external {
        UserExp storage status_user = userMapping[_msgSender()];
        require(status_user.id != 0, "account not exist");
        require(status_user.exchangeStatus == 1, "this account is not for sales");
        status_user.exchangeStatus = 0;
        status_user.askPrice = 0;
        emit OfferDelist(_msgSender());
    }

    function TransferAccount(address seller_account, address buyer_account) private {
        UserExp memory status_user = userMapping[seller_account];
        UserExp storage new_status_user = userMapping[buyer_account];
        User memory user_seller = rUserMapping[rid][seller_account];
        User storage user = rUserMapping[rid][buyer_account];

        user.id = user_seller.id;
        user.userAddress = buyer_account;
        user.freeAmount = user_seller.freeAmount;
        user.freezeAmount = user_seller.freezeAmount;
        user.lineAmount = user_seller.lineAmount;
        user.inviteAmount = user_seller.inviteAmount;
        user.bonusAmount = user_seller.bonusAmount;


        user.dayBonusAmount = user_seller.dayBonusAmount;
        user.dayMgmsAmount = user_seller.dayMgmsAmount;
        user.dayRoseAmount = user_seller.dayRoseAmount;

        user.directAmountRetain = user_seller.directAmountRetain;

        user.roseToken = user_seller.roseToken;


        user.level = user_seller.level;
        user.lineLevel = user_seller.lineLevel;

        user.liquidityLevel = user_seller.liquidityLevel;

        user.resTime = user_seller.resTime;

        user.investTimes = user_seller.investTimes;


        user.inviteCode = user_seller.inviteCode;

        user.deViciCode = user_seller.deViciCode;


        user.rewardIndex = user_seller.rewardIndex;
        user.lastRwTime = user_seller.lastRwTime;

        user.settleTime = user_seller.settleTime;


        user.childrenUserID = user_seller.childrenUserID;
        user.childrenCount = user_seller.childrenCount;


        new_status_user.userAddress = buyer_account;
        new_status_user.exchangeStatus = 0;
        new_status_user.askPrice = 0;
        new_status_user.inviteCode = status_user.inviteCode;
        new_status_user.deViciCode = status_user.deViciCode;
        new_status_user.id = status_user.id;
        new_status_user.status = status_user.status;


        addressMapping[status_user.inviteCode] = buyer_account;
        indexMapping[status_user.id] = buyer_account;

        delete userMapping[seller_account];
        delete rUserMapping[rid][seller_account];
    }

    //take offer from the listed account in the exchange and proceed moving accounts
    function takeOffer(address seller_account, address buyer_account) public isHuman() payable {
        UserExp memory status_user = userMapping[seller_account];
        require(status_user.id != 0, "account not exist");
        require(status_user.exchangeStatus == 1, "this account is not for sales");
        require(msg.value >= status_user.askPrice, "the price is not correct");
        uint agent = 0;
        uint seller = 0;
        uint money = msg.value;
        (agent, seller) = exchange_handling_split(money);
        sendMoneyToUser(devAddr, agent);
        sendMoneyToUser(status_user.userAddress, seller);
        TransferAccount(seller_account, buyer_account);
        emit CloseDeal(_msgSender(), seller_account, buyer_account, agent);
    }

    //the only way to make privacy transfer..
    function takeOfferWithRose(address seller_account, address buyer_account) public isHuman() payable returns (uint){
        if (!isTokenReady()) {
            // account is not for sales
            return 1;
        }
        UserExp memory status_user = userMapping[seller_account];
        if (status_user.id == 0) {
            // account not exist
            return 2;
        }
        if (status_user.exchangeStatus != 1) {
            // account is not for sales
            return 3;
        }
        uint token_price = status_user.askPrice.div(roseRate).mul(token.getDecimals());
        uint receive_amount_token = token.allowance(_msgSender(), address(this));
        if (receive_amount_token < token_price) {
            return 4;
        }
        bool result = token.transferFrom(_msgSenderReceivable().makePayable(), address(this), receive_amount_token);
        if (!result) {
            return 5;
        }
        TransferAccount(seller_account, buyer_account);
        return 0;
    }
}
