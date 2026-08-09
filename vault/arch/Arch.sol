pragma solidity ^0.6.12;

import "../vendor/v0.6/ReentrancyGuard.sol";
import "../vendor/v0.6/Address.sol";
import "../vendor/v0.6/RoleIsland.sol";
import "./Config.sol";
import "./Common.sol";

interface IDeadPeopleTransfer {
    function declareEnd(uint round_game, uint[] ref, uint[] rip1, uint[] rip2) external;
}


interface IMintToken {
    function totalSupply() external view returns (uint256);

    function balanceOf(address account) external view returns (uint256);

    function allowance(address owner, address spender) external view returns (uint256);

    function transfer(address recipient, uint256 amount) external returns (bool);

    function approve(address spender, uint256 amount) external returns (bool);

    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);

    function mint(address receiver, uint amount) external returns (bool);

    function burn(uint256 amount) external;

    function burnFrom(address account, uint256 amount) external;

    function cap() external returns (uint256);

    function getDecimals() external view returns (uint8);
}


contract Arch is ReentrancyGuard, RoleIsland, Config {

    address internal tokenAddress;
    mapping(address => uint256) cLiquidPool;
    mapping(address => uint256) cTotalMinted;


    event ConfigLimitSet(uint a, uint b, uint c);
    event EndPhaseStart(uint phase, uint b0, uint b1, uint b2);
    event EndPhaseLine(uint phase, uint level_members);
    event EndPhaseEnd(uint new_phase, uint start_phase_time);
    event ConfigModeChange(uint mod_id);
    event EndTimeMining(address account, uint rose_units);
    event FundLevelUp(uint nlevel, uint8 fillMode, uint leftOver);
    event MiningFendi(address user, uint add);
    event BangKok(uint256 time);


    struct User {
        uint id;
        address userAddress;
        uint freeAmount;
        uint freezeAmount;
        uint lineAmount;
        //daily reward sum
        uint ronActiveAmount;
        uint ronMgmsAmount;
        uint dayFendiAmount;
        //accumulate invite earning saved.
        uint basicProfitAmount;
        uint mToken;
        //liquidity level
        uint liquidityLevel;
        uint vestingAmount;
        //level up and now
        uint wlevel;
        uint resTime;
        uint investTimes;
        string inviteCode;
        string deViciCode;
        uint rewardIndex;
        uint lastRwTime;
        uint settleTime;
    }

    struct UserExp {
        uint id;
        //the user account address
        address userAddress;
        //the invitation code to share
        string inviteCode;
        //the upline invitation code
        string deViciCode;
        //phase played
        uint activePhase;
        //phase status
        uint opcodeState;
        // children ids
        uint[] childrenUserID;
        //total direct count for this user
        uint childrenCount;
        //total count for this user
        uint teamCount;
    }

    struct Level {
        uint256 min;
        uint256 max;
        uint256 preparation_time;
        uint256 life_time;
        uint256 fund_target;
        uint256 accumulateFundTarget;
    }

    IMintToken public valToken;

    constructor(address feeToken){
        valToken = IMintToken(feeToken);
    }

    //the preparation
    uint internal phaseStartTime = 0;
    uint internal levelStartTime = 0;
    uint internal nextLevelOpenTime = 0;
    //pending for next level
    uint8 internal nextLevelGate = 0;
    uint8 internal burnStatus = 0;
    uint8 internal canImport = 1;
    uint8 internal sinkSwitch = 0;
    uint8 internal fillLevelMode = 0;

    uint internal uid = 0;
    uint internal rid = 1;

    uint internal canSetStartTime = 1;
    uint internal reborn_time = 6 hours;
    uint internal travel_time = 12 minutes;
    //withdraw money by 30 minutes each time.
    uint internal withdraw_interval = 30 minutes;
    uint internal level_life_time = 120 minutes;
    uint internal next_level_time = 60 minutes;
    uint internal mature_circles = 5;
    //total unique address count in this game
    mapping(uint => uint) rInvestCount;
    //all income in the current game
    mapping(uint => uint) rInvestLot;
    //the total investment on this level in the current game
    mapping(uint => uint) rLevelPool;
    //
    mapping(uint => uint) rGrand;
    //just the level of current game
    mapping(uint => uint) rWaterLevel;
    mapping(uint => uint[3]) rEndPhaseTasks;
    //only use for queue user in the ID
    mapping(uint => uint[]) rLineMap;
    // round ID -> Level ID -> player list
    mapping(uint => mapping(uint => uint[])) rLevelList;
    // round ID -> Account Address -> User Data
    mapping(uint => mapping(address => User)) rUserMapping;
    mapping(address => UserExp) userMapping;
    mapping(string => address) addressMapping; // the invite code for this address
    mapping(uint => address) indexMapping;
    mapping(uint => Level) rLevelParams;

    constructor () public {
    }

    function() external payable {
    }

    function whatTime() external view returns (uint){
        return now;
    }

    function getAddressByID(uint gameID, uint uid) public view returns (address){
        return rUserMapping[gameID][uid].userAddress;
    }


    function addLiq(uint n) internal {
        cLiquidPool[tokenAddress] = cLiquidPool[tokenAddress].add(n);
    }

    function addConsume(uint n) internal {
        cTotalMinted[tokenAddress] = cTotalMinted[tokenAddress].add(n);
    }

    function reduceLiq(uint256 linedAmount, uint256 amount) private {
        if (cLiquidPool[tokenAddress] > amount && linedAmount > 0) {
            cLiquidPool[tokenAddress] = cLiquidPool[tokenAddress].sub(amount);
        }
    }

    function isTokenReady() private view returns (bool){
        return address(token) != address(0);
    }

    function mintNewToken(address recipient, uint q) internal nonReentrant returns (bool){
        if (q == 0 || !isTokenReady()) {
            return false;
        }
        bool result = token.mint(recipient, q);
        if (!result) {
            return false;
        }
        User storage user_pu = rUserMapping[rid][recipient];
        user_pu.mToken = user_pu.mToken.add(q);
        addConsume(q);
        emit MiningFendi(recipient, q);
        return true;
    }

    function setMiningToken(address addr) external onlyWhitelistAdmin {
        require(addr.isContract(), "not a contract");
        token = IMintToken(addr);
        tokenAddress = addr;
        emit ConfigModeChange(7);
    }


    function nihon(uint h) external onlyWhitelistAdmin {
        require(h == 1 || h == 0 || h == 2, "invalid line switching code..");
        fillLevelMode = uint8(h);
        emit ConfigModeChange(24);
    }

    function minago(uint h) external onlyWhitelistAdmin {
        require(h == 1 || h == 0, "invalid line switching code..");
        burnStatus = uint8(h);
        emit ConfigModeChange(25);
    }

    function canGoToVegas() public view returns (bool) {
        return phaseStartTime != 0 && now > phaseStartTime;
    }

    function sum_account(User memory userData) private pure returns (uint256){
        return userData.freezeAmount.add(userData.freeAmount).add(userData.lineAmount);
    }

    /**
         just to taking out the liquidity only
     */
    function seattleLiq(uint amount) public isHuman() returns (bool){
        require(canGoToVegas(), "no try");
        User storage user = rUserMapping[rid][_msgSender()];
        require(user.id != 0, "user not exist");
        require(amount > trx, "mini amount not hit");

        uint256 Lfund = 0;

        if (user.lineAmount >= amount) {
            uint256 amountFinal = sinkProcess(amount);
            Lfund = user.lineAmount;
            user.lineAmount = Lfund.sub(amountFinal);
            reduceLiq(Lfund, amountFinal);
            sendMoneyToUser(_msgSenderReceivable(), amountFinal);
            user.settleTime = now;
            user.liquidityLevel = getQueneLevel(user.lineAmount);
        } else {
            return false;
        }
        return true;
    }

    //settle the money from the investor principle withdrawal of the money form the bank
    function seattle(uint declareAmount) public isHuman() returns (bool){
        require(canGoToVegas(), "no try");
        User storage user = rUserMapping[rid][_msgSender()];
        require(user.id != 0, "user not exist");
        userConsolidate();

        if (now.sub(user.settleTime) <= withdraw_interval) {
            return false;
        }

        uint256 FFund = 0;
        uint256 f11 = 0;
        uint256 f12 = 0;
        bool isEnough = false;
        uint256 pre_approved = 0;

        if (user.freeAmount >= declareAmount) {
            FFund = declareAmount;
        } else {
            return false;
        }

        (isEnough, f11) = isEnoughBalance(FFund);
        f12 = upperLimitProcess(f11);
        pre_approved = sinkProcess(f12);

        if (pre_approved < trx || !isEnough) {
            return false;
        }

        user.freeAmount = user.freeAmount.sub(pre_approved);
        user.settleTime = now;
        sendMoneyToUser(_msgSenderReceivable(), pre_approved);
        return true;
    }
    /**
    this is only for ETH

    function increaseStaking() public isHuman nonReentrant payable {
        UserExp storage user_map = userMapping[_msgSender()];
        require(user_map.id > 0, "user not exist");
        stakingVal(msg.value);
    }
   **/

    function increaseStaking(uint256 k) public isHuman nonReentrant {
        uint256 allowance = valToken.allowance(msg.sender, address(this));
        require(allowance >= k, "Check the token allowance");
        valToken.transferFrom(msg.sender, address(this), k);
        UserExp storage user_map = userMapping[_msgSender()];
        require(user_map.id > 0, "user not exist");
        stakingVal(k);
    }


    //enter the game and register user with code and invite code only on TRX
    function firstEntry(string memory inviteCode, string memory deViciCode, uint256 k) public isHuman nonReentrant payable {
        require(canGoToVegas(), "no, try");
        uint256 allowance = valToken.allowance(msg.sender, address(this));
        require(allowance >= k, "Check the token allowance");
        valToken.transferFrom(msg.sender, address(this), k);
        enterInv(inviteCode, deViciCode, k);
    }


    function stakingVal(uint liquidity) internal {
        User storage user = rUserMapping[rid][_msgSender()];
        user.lineAmount = user.lineAmount.add(liquidity);
        user.liquidityLevel = getQueneLevel(user.lineAmount);
        addLiq(liquidity);
    }


    //enter the game and register user with code and invite code
    function enterInv(string memory inviteCode, string memory deViciCode, uint256 amount) internal {
        UserExp storage user_map = userMapping[_msgSender()];
        if (user_map.id == 0) {
            //- new account only
            require(validate_invitation_code(inviteCode), "invalid invite code");
            address beCodeAddr = addressMapping[deViciCode];
            require(confirmInviteCode(deViciCode), "deViciCode not exist");
            require(beCodeAddr != _msgSender(), "beCodeAddr can't be self");
            require(!confirmInviteCode(inviteCode), "invite code is used");
            registerUserStatus(_msgSender(), inviteCode, deViciCode);
        } else {
            if (addressMapping[inviteCode] == _msgSender() && user_map.activePhase != rid) {
                registerOldMember(_msgSender(), user_map.activePhase);
            }
        }

        uint fz1 = 0;
        uint iv2 = 0;
        (fz1, iv2) = fvSplit(amount);

        //current user
        User storage user = rUserMapping[rid][_msgSender()];
        if (user.id != 0) {
            //existing account
            //uint sumx = sum_account(user);
            require(user.freezeAmount.add(user.lineAmount) == 0, "only once invest");
        } else {
            //new account
            user.id = user_map.id;
            user.userAddress = _msgSender();
            user.inviteCode = user_map.inviteCode;
            user.deViciCode = user_map.deViciCode;
        }

        uint8 status = fillUpByPending(fz1);

        if (status == 3 || status == 2) {
            user.freezeAmount = fz1;
            user.lineAmount = iv2;

            user_map.teamCount = 1;
            user.liquidityLevel = getQueneLevel(iv2);

            rInvestCount[rid] = rInvestCount[rid].add(1);
            rInvestLot[rid] = rInvestLot[rid].add(fz1);
            rLevelPool[rid] = rLevelPool[rid].add(fz1);
            addLiq(iv2);

            water_watch(user.id);
            user.wlevel = rWaterLevel[rid];

            // rLineMap[rid].push(user.id);
            residualCalc(user.userAddress);

        } else if (status == 1) {
            //only allow to add to liquidity
            user.lineAmount = iv2.add(fz1);

            user_map.teamCount = 1;
            user.liquidityLevel = getQueneLevel(iv2.add(fz1));

            rInvestCount[rid] = rInvestCount[rid].add(1);
            addLiq(iv2.add(fz1));
            user.wlevel = rWaterLevel[rid];
            residualCalc(user.userAddress);

        } else if (status == 0) {
            user.freezeAmount = fz1;
            user.lineAmount = iv2;

            user_map.teamCount = 1;
            user.liquidityLevel = getQueneLevel(iv2);

            rInvestCount[rid] = rInvestCount[rid].add(1);
            rInvestLot[rid] = rInvestLot[rid].add(fz1);
            addLiq(iv2);
            //replaced the rLevelPool

            user.wlevel = rWaterLevel[rid];
            residualCalc(user.userAddress);
        }

    }

    /** Starting up this game for importing the members */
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


    function sendMoneyToUser(address receivable, uint money) internal {
        if (money > 0) {
            valToken.transfer(receivable, money);
        }
    }


    function residualCalc(address target_address) private {
        User storage user = rUserMapping[rid][target_address];
        //first start of the calculations
        user.ronActiveAmount = 0;
        user.ronMgmsAmount = 0;
        user.investTimes = 0;
        user.basicProfitAmount = user.freezeAmount.mul(13).div(100);

        UserExp storage useStatus = userMapping[target_address];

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

        // from the burn algo
        if (burnStatus == 1) {
            if (user.freezeAmount > up_user.freezeAmount) {
                crystal_cap = up_user.freezeAmount;
            } else {
                crystal_cap = user.freezeAmount;
            }
        } else {
            crystal_cap = user.freezeAmount;
        }

        travel_update(tmpReferrer);
    }

    function water_watch(uint user_id) private {
        uint[4] memory stats = tokyoParis(rInvestLot[rid]);
        uint level = stats[0];
        uint left_fill = stats[1];

        if (rWaterLevel[rid] != level) {
            if (level < 49) {

                if (fillLevelMode == 0) {
                    levelup(left_fill);
                    levelLife();
                }

                if (fillLevelMode == 1) {
                    fillModeLqOp(user_id, left_fill);
                    levelup(0);
                    levelLife();
                }

                if (fillLevelMode == 2 && nextLevelGate == 0) {
                    nextLevelGate = 1;
                    nextLevelOpenTime = now.add(next_level_time);
                    fillModeLqOp(user_id, left_fill);
                }
            }
        }

        uint[] storage list = rLevelList[rid][level];
        list.push(user_id);
    }

    function getNextLevelStartTime() internal view returns (uint256){
        return nextLevelOpenTime;
    }

    function fillUpByPending(uint first_amount) private returns (uint8) {
        if (fillLevelMode == 2) {
            if (nextLevelGate == 1) {
                if (getNextLevelStartTime() < now) {
                    nextLevelGate = 0;
                    levelup(first_amount);
                    levelLife();
                    return 0;
                }
                return 1;
            }
            return 2;
        }
        return 3;
    }

    function levelup(uint pre) private {
        rLevelPool[rid] = pre;
        rWaterLevel[rid] = rWaterLevel[rid].add(1);
        emit FundLevelUp(rWaterLevel[rid], fillLevelMode, pre);
    }

    function levelLife() private {
        levelStartTime = now;
        level_life_time = level_life_time.mul(130).div(100);
    }

    function fillModeLqOp(uint userId, uint prefill) private {
        address userMemAddr = indexMapping[userId];
        User storage user = rUserMapping[rid][userMemAddr];
        user.lineAmount = user.lineAmount.add(prefill);
        user.liquidityLevel = getQueneLevel(user.lineAmount);
        user.freezeAmount = user.freezeAmount.sub(prefill);
        addLiq(prefill);
    }
    /**
        to trigger reborn arrangement
    **/
    function prelude() public {
        require(canGoToVegas(), "not started");
        if (isTimesUp()) {
            canSetStartTime = 1;
            phaseStartTime = 0;
            uint end0count = rLevelList[rid][rWaterLevel[rid]].length;
            uint end1count = rLevelList[rid][rWaterLevel[rid].sub(1)].length;
            uint end2count = rLevelList[rid][rWaterLevel[rid].sub(2)].length;
            // this round of people will be refunded
            rEndPhaseTasks[rid][0] = end0count;
            // this round of people will be locked
            rEndPhaseTasks[rid][1] = end1count;
            // this round of people will be locked
            rEndPhaseTasks[rid][2] = end2count;
            emit EndPhaseStart(rid, end0count, end1count, end2count);
        }
    }

    //  the stage stands for the order of the round ended.
    function EndPhaseOp(uint from, uint to, uint stage) public onlyWhitelistAdmin returns (uint){
        require(stage >= 0 && stage < 3, "invalid -stage");
        require(rEndPhaseTasks[rid][stage] >= to, "invalid to element");
        uint level = rWaterLevel[rid].sub(stage);
        uint[] memory userIdList = rLevelList[rid][level];
        for (uint i = from; i <= to; i++) {

            address tmpUserAddr = indexMapping[userIdList[i]];
            UserExp memory enduser = userMapping[tmpUserAddr];

            if (stage == 0) {
                enduser.opcodeState = 2;
            } else if (stage == 1 || stage == 2) {
                enduser.opcodeState = 1;
            }

            if (rEndPhaseTasks[rid][stage].sub(1) == i) {
                rEndPhaseTasks[rid][stage] = 0;
                emit EndPhaseLine(rid, level);
            }
        }


        if (readyUpPhase()) {
            return 4;
        } else {
            //continue
            return 0;
        }
    }

    function readyUpPhase() private returns (bool){
        uint e0 = rEndPhaseTasks[rid][0];
        uint e1 = rEndPhaseTasks[rid][1];
        uint e2 = rEndPhaseTasks[rid][2];
        uint csi = e0.add(e2).add(e1);
        if (csi == 0) {
            if (rWaterLevel[rid] < 4) {
                aliveTest();
            }
            phaseStartTime = now.add(reborn_time).div(1 hours).mul(1 hours);
            levelStartTime = phaseStartTime;
            rid++;
            rWaterLevel[rid] = 1;
            canSetStartTime = 0;
            emit EndPhaseEnd(rid, phaseStartTime);
            return true;
        }

        return false;
    }

    function update_account_param(uint8 op, address target_address, uint phaseID) private {
        User storage safe_member = rUserMapping[phaseID][target_address];

        if (op == 0) {
            //success unlock fund and obtain profit
            uint result_amount = safe_member.freezeAmount
            .add(safe_member.basicProfitAmount)
            .add(safe_member.ronActiveAmount)
            .add(safe_member.ronMgmsAmount);

            safe_member.freeAmount = result_amount;
            safe_member.freezeAmount = 0;
            safe_member.basicProfitAmount = 0;
            safe_member.ronMgmsAmount = 0;
            safe_member.ronActiveAmount = 0;
        } else if (op == 1) {
            //failed to raise money and result half of refund
            safe_member.freeAmount = safe_member.freezeAmount.div(2);
            safe_member.freezeAmount = 0;
            safe_member.basicProfitAmount = 0;
            safe_member.ronMgmsAmount = 0;
            safe_member.ronActiveAmount = 0;

        } else if (op == 2) {
            //failed to raise money and gets full refund
            safe_member.freeAmount = safe_member.freezeAmount;
            safe_member.freezeAmount = 0;
            safe_member.basicProfitAmount = 0;
            safe_member.ronMgmsAmount = 0;
            safe_member.ronActiveAmount = 0;
        }
    }


    function travel_update(string memory deViciCode) private {
        string memory tmpReferrer = deViciCode;
        for (uint i = 1; i <= 5; i++) {
            if (compareStr(tmpReferrer, "")) {
                break;
            }
            address tmpUserAddr = addressMapping[tmpReferrer];
            UserExp memory userinexp = userMapping[tmpUserAddr];
            User storage calUser = rUserMapping[rid][tmpUserAddr];
            userinexp.teamCount = userinexp.teamCount.add(1);
            calUser.ronActiveAmount = calDirectAmount(userinexp, calUser);
            calUser.ronMgmsAmount = calManagementAmount(userinexp, calUser);
            tmpReferrer = userinexp.deViciCode;
        }
    }

    function calManagementAmount(UserExp memory _user, User memory _userp) internal pure returns (uint){
        uint rate = team_income_factor(_user.childrenCount, _user.teamCount);
        uint freeze_amount = _userp.freezeAmount;
        return freeze_amount.mul(rate).div(1000);
    }

    function calDirectAmount(UserExp memory _userexp, User memory _userp) internal view returns (uint activeb){
        if (_userexp.childrenCount >= 10) {
            activeb = getChildrenDynamic(_userp.userAddress, _userp.id, 1, 5, 0);
        } else if (_userexp.childrenCount >= 5) {
            activeb = getChildrenDynamic(_userp.userAddress, _userp.id, 1, 3, 0);
        } else if (_userexp.childrenCount >= 2) {
            activeb = getChildrenDynamic(_userp.userAddress, _userp.id, 1, 1, 0);
        } else {
            activeb = 0;
        }

        if (activeb > _userp.freezeAmount.mul(activeBonusCap(_userp.liquidityLevel)).div(100)) {
            activeb = _userp.freezeAmount.mul(activeBonusCap(_userp.liquidityLevel)).div(100);
        }

        return activeb;
    }

    //take care the burn case.
    function activeBonusCal(uint childFreeze, uint myFreeze, uint d_level) private view returns (uint staticReward){
        if (burnStatus == 1) {
            if (childFreeze >= myFreeze) {
                staticReward = myFreeze.mul(active_income_factor(d_level));
            } else {
                staticReward = childFreeze.mul(active_income_factor(d_level));
            }
        } else {
            staticReward = childFreeze.mul(active_income_factor(d_level));
        }
        return staticReward;
    }

    function getChildrenDynamic(address _add, uint _par, uint generation, uint endGeneration, uint total) private view returns (uint){
        address userAddr = indexMapping[_par];
        User memory _user = rUserMapping[rid][userAddr];
        uint funding_level = _user.wlevel;
        uint ifreeze = _user.freezeAmount;
        uint[] memory childrenIDs = userMapping[userAddr].childrenUserID;
        uint myTotal = 0;
        address _address = _add;
        uint times = generation;
        uint nex_times = generation + 1;
        uint _end_gen = endGeneration;
        for (uint i = 0; i < childrenIDs.length; i ++) {
            // User memory _childUser = addressToUser[childrenIDs[i]];
            uint child_id = childrenIDs[i];
            address child_address = indexMapping[child_id];
            UserExp memory childexp = userMapping[child_address];
            User memory child_user = rUserMapping[rid][child_address];
            if (child_user.wlevel >= funding_level && child_user.wlevel <= funding_level + 3) {
                uint child_user_freeze_amount = child_user.freezeAmount;
                uint reward = activeBonusCal(child_user_freeze_amount, ifreeze, childexp.childrenCount);
                //do the next generation children
                if (times < _end_gen) {
                    myTotal = getChildrenDynamic(_address, child_id, nex_times, _end_gen, 0);
                }
                myTotal = myTotal.add(reward.div(1000));
            }
        }
        return myTotal.add(total);
    }

    /**
       The take out amount sub the amount = the final determined withdrawal amount
    **/
    function sinkProcess(uint256 amount) private view returns (uint256 RAmount){
        if (sinkSwitch == 0) {
            RAmount = amount;
            return RAmount;
        } else {
            uint modLeft = amount.mod(mini_withdraw_size);
            RAmount = amount.sub(modLeft);
            return RAmount;
        }
    }

    //the take out amount sub the amount = the final determined withdrawal amount
    function upperLimitProcess(uint256 amount) private view returns (uint ActualAmount){
        if (amount >= max_withdraw_size) {
            ActualAmount = max_withdraw_size;
            return ActualAmount;
        } else {
            ActualAmount = amount;
            return ActualAmount;
        }
    }

    //clamp the investment value into the max and the extra
    function fvSplit(uint256 sum) private view returns (uint freeze, uint invest){
        //queued amount conversion
        if (sum > _max_cap(rWaterLevel[rid], isLocked())) {
            freeze = _max_cap(rWaterLevel[rid], isLocked());
            invest = sum.sub(_max_cap(rWaterLevel[rid], isLocked()));
        } else {
            freeze = sum;
            invest = 0;
        }
    }

    function reinvestment() public isHuman() returns (bool){
        require(canGoToVegas(), "no try");

        uint8 status_code = play_status(_msgSender());

        if (status_code != 1) {
            return false;
        }

        update_account_param(0, _msgSender(), rid);

        User storage user = rUserMapping[rid][_msgSender()];
        UserExp memory usedp = userMapping[_msgSender()];

        uint investAmount = user.lineAmount
        .add(user.freeAmount)
        .add(user.ronMgmsAmount)
        .add(user.ronActiveAmount);

        if (investAmount <= 0) {
            return false;
        }


        uint fz1 = 0;
        uint iv2 = 0;
        (fz1, iv2) = fvSplit(investAmount);


        uint8 status = fillUpByPending(fz1);

        if (status == 3 || status == 2) {
            rLineMap[rid].push(user.id);
            rInvestLot[rid] = rInvestLot[rid].add(fz1);
            rLevelPool[rid] = rLevelPool[rid].add(fz1);

            user.freeAmount = 0;
            user.freezeAmount = fz1;
            user.lineAmount = iv2;
            user.basicProfitAmount = fz1.mul(13).div(100);
            user.liquidityLevel = getQueneLevel(iv2);

            user.ronActiveAmount = 0;
            user.ronMgmsAmount = calManagementAmount(usedp, user);

            user.investTimes = user.investTimes.add(1);

            water_watch(user.id);
            user.wlevel = rWaterLevel[rid];

        } else if (status == 1) {
            //only allow to add to liquidity
            user.freeAmount = 0;
            user.freezeAmount = 0;
            user.lineAmount = investAmount;
            user.basicProfitAmount = 0;
            user.liquidityLevel = getQueneLevel(investAmount);

            user.ronActiveAmount = 0;
            user.ronMgmsAmount = 0;
            user.investTimes = user.investTimes.add(1);

            rLineMap[rid].push(user.id);
            addLiq(investAmount);
        } else if (status == 0) {
            rLineMap[rid].push(user.id);
            rInvestLot[rid] = rInvestLot[rid].add(fz1);
            //replaced the rLevelPool

            user.freeAmount = 0;
            user.freezeAmount = fz1;
            user.lineAmount = iv2;
            user.basicProfitAmount = fz1.mul(13).div(100);
            user.liquidityLevel = getQueneLevel(iv2);

            user.ronActiveAmount = 0;
            user.ronMgmsAmount = calManagementAmount(usedp, user);

            user.investTimes = user.investTimes.add(1);

            water_watch(user.id);
            user.wlevel = rWaterLevel[rid];
        }


        return true;
    }

    //standard release each 12 hours and only 5 times
    function miningFinance(uint start, uint end) external onlyWhitelistAdmin returns (uint) {
        require(start >= 1, "invalid start index");
        if (end >= rInvestCount[rid]) {
            end = rInvestCount[rid];
        }
        for (uint i = start; i <= end; i++) {
            address userAddr = indexMapping[i];
            User storage user = rUserMapping[rid][userAddr];

            if (user.id == 0) {
                continue;
            }

            //check operation time interval
            if (now.sub(user.lastRwTime) <= travel_time) {
                continue;
            }

            // user line amount
            if (user.lineAmount == 0 || user.liquidityLevel == 0) {
                continue;
            }

            user.lastRwTime = now;
            uint partial_amount = liquidityInterest(user.lineAmount, sum_account(user), cLiquidPool[tokenAddress], cTotalMinted[tokenAddress]);
            uint liquidity_bonus = partial_amount.mul(travel_time).div(1 days);
            user.dayFendiAmount = partial_amount;

            if (user.vestingAmount > 0) {
                uint vested = vestMining(cLiquidPool[tokenAddress], user.lineAmount);
                user.vestingAmount = user.vestingAmount.sub(vested);
                user.freeAmount = user.freeAmount.add(vested);
            }

            //set the upper bounce of the send limit
            bool result = mintNewToken(userAddr, liquidity_bonus);
            if (!result) {
                return 1;
            }
        }
        return 0;
    }

    function isEnoughBalance(uint sendMoney) private view returns (bool, uint){
        uint256 bal = valToken.balanceOf(address(this));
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

    function confirmInviteCode(string memory code) public view returns (bool) {
        address f = addressMapping[code];
        return uint(f) != 0;
    }

    function getUserAddressByCode(string memory code) public view returns (address) {
        require(isWhitelistAdmin(_msgSender()), "Permission denied");
        return addressMapping[code];
    }

    function isTimesUp() private view returns (bool){
        return now.sub(levelStartTime) > level_life_time && rWaterLevel[rid] > 1;
    }

    function registerOldMember(address u, uint ophase) private {
        UserExp storage mExp = userMapping[u];
        //current user
        User storage o = rUserMapping[ophase][u];
        User storage n = rUserMapping[rid][u];

        update_account_param(uint8(mExp.opcodeState), u, ophase);
        mExp.opcodeState = 8;

        uint sumAcc = sum_account(o);
        n.vestingAmount = sumAcc;
        o.vestingAmount = 0;
        o.freezeAmount = 0;
        o.lineAmount = 0;
        o.freeAmount = 0;
        o.basicProfitAmount = 0;
        o.ronActiveAmount = 0;
        o.ronMgmsAmount = 0;
        o.dayFendiAmount = 0;
        n.mToken = o.mToken;
        mExp.activePhase = rid;
    }

    function childrenActiveCount(UserExp memory expuser) private view returns (uint active_child_count){
        active_child_count = 0;
        for (uint i = 0; i < expuser.childrenCount; i++) {

            uint regUid = expuser.childrenUserID[i];
            address u = indexMapping[regUid];

            //edit the child
            UserExp memory chiluser = userMapping[u];

            if (chiluser.activePhase == rid) {
                active_child_count++;
            }
        }

        return active_child_count;
    }

    //Ikebukuro
    function registerUserStatus(address u, string memory inviteCode, string memory uplineCode) private {
        UserExp storage user_map = userMapping[u];
        address codeAddress = addressMapping[uplineCode];
        // User storage referer = rUserMapping[rid][codeAddress];
        UserExp storage referer = userMapping[codeAddress];

        uid++;
        user_map.id = uid;
        user_map.userAddress = u;
        user_map.inviteCode = inviteCode;
        user_map.deViciCode = uplineCode;
        user_map.activePhase = rid;
        addressMapping[inviteCode] = u;
        indexMapping[uid] = u;

        referer.childrenUserID.push(uid);
        referer.childrenCount = referer.childrenUserID.length;

        if (uid <= 5) {
            rInvestCount[rid] = rInvestCount[rid].add(1);
        }

        uint[] storage listls = rLineMap[rid];
        listls.push(uid);
    }
    /*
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
        }*/

    function clockInfo() external onlyWhitelistAdmin view returns (
        uint _withdraw_interval,
        uint _travel_time,
        uint _end_period,
        uint _mature_circles,
        uint _level_life,
        uint _level_start,
        uint _phase_start,
        uint _next_gate,
        uint _next_level_time
    ){
        _withdraw_interval = withdraw_interval;
        _travel_time = travel_time;
        _end_period = reborn_time;
        _mature_circles = mature_circles;
        _level_life = level_life_time;
        _level_start = levelStartTime;
        _phase_start = phaseStartTime;
        _next_gate = nextLevelOpenTime;
        _next_level_time = next_level_time;
    }

    function showDay() public view returns (uint[31] memory sysInfod) {
        uint sum_history = 0;
        for (uint k = rid; k > 0; k--) {
            sum_history = sum_history + rInvestLot[k];
        }
        uint[4] memory stats = tokyoParis(rInvestLot[rid]);
        sysInfod[0] = rid;
        sysInfod[1] = uid;
        sysInfod[2] = phaseStartTime;
        sysInfod[3] = rInvestCount[rid];
        sysInfod[4] = rInvestLot[rid];
        // level pool
        sysInfod[5] = rLevelPool[rid];
        // liquidity pool
        sysInfod[6] = cLiquidPool[tokenAddress];
        // current water
        sysInfod[7] = stats[1];
        // withdraw limit
        sysInfod[8] = max_withdraw_size;
        // can import
        sysInfod[9] = canImport;
        // water level
        sysInfod[10] = stats[0];
        // line count
        sysInfod[11] = rLineMap[rid].length;
        // can start time
        sysInfod[12] = canSetStartTime;
        // disk start time
        sysInfod[13] = levelStartTime;
        // current disk operation time
        sysInfod[14] = level_life_time;
        sysInfod[15] = levelStartTime.add(level_life_time);
        sysInfod[16] = canGoToVegas() ? 1 : 0;
        // input limit for freeze amount
        sysInfod[17] = _max_cap(rWaterLevel[rid], isLocked());
        // token is already setup
        sysInfod[18] = isTokenReady() ? 1 : 0;
        // complete percentage on level
        sysInfod[19] = stats[3];
        // mining difficulty
        sysInfod[20] = vasFunnel(cTotalMinted[tokenAddress]);
        // water limit on single round
        sysInfod[21] = stats[2];
        // total consumed token
        sysInfod[22] = cTotalMinted[tokenAddress];
        sysInfod[23] = sum_history;
        sysInfod[24] = cPerTokenUsdt[tokenAddress];
        //mini withdrawal limit
        sysInfod[25] = mini_withdraw_size;
        sysInfod[26] = fillLevelMode;
        sysInfod[27] = sinkSwitch;
        sysInfod[28] = next_level_time;
        sysInfod[29] = nextLevelOpenTime;
        sysInfod[30] = nextLevelGate;

        return sysInfod;
    }

    // play status is now on the move
    function play_status(address user_address_member) private view returns (uint8){
        User memory user = rUserMapping[rid][user_address_member];
        uint8 current_level = uint8(rWaterLevel[rid]);
        uint8 require_safe_level = uint8(user.wlevel.add(2));
        uint8 user_level = uint8(user.wlevel);
        uint8 user_level_1 = uint8(user.wlevel.add(1));
        if (user.id <= 0) {
            return 99;
        }
        //time out consolidation only
        if (isTimesUp()) {
            if (user.freezeAmount > 0 && current_level == user_level) {
                return 3;
            }
            if (user.freezeAmount > 0 && current_level == user_level_1) {
                return 4;
            }
            if (user.freezeAmount > 0 && current_level == require_safe_level) {
                return 2;
            }
        }
        //safe and success from release money from the plot
        if (user.freezeAmount > 0 && require_safe_level < current_level) {
            return 1;
        } else {
            return 0;
        }
    }

    function userConsolidate() public {
        uint8 n = play_status(_msgSender());
        if (n == 1) {
            update_account_param(0, _msgSender(), rid);
        }
        if (n == 3) {
            update_account_param(2, _msgSender(), rid);
        }
        if (n == 4 || n == 2) {
            update_account_param(1, _msgSender(), rid);
        }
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
        personal[4] = play_status(member);
        personal[5] = user.vestingAmount;
        personal[6] = user.mToken;
        personal[7] = status_data.teamCount;
        personal[8] = user.ronActiveAmount;
        personal[9] = user.rewardIndex;
        personal[10] = user.investTimes;
        personal[11] = user.wlevel;
        personal[12] = user.liquidityLevel;
        personal[13] = user.lastRwTime;
        personal[14] = childrenActiveCount(status_data);
        personal[15] = status_data.opcodeState;
        personal[16] = status_data.activePhase;
        //direct count
        personal[17] = status_data.childrenCount;
        personal[18] = user.basicProfitAmount;
        personal[19] = user.ronMgmsAmount;
        personal[20] = user.dayFendiAmount;
        return personal;
    }

    function getManagementCount(uint userid, uint roundId) private view returns (uint){
        uint count = 0;
        address userMemberAddr = indexMapping[userid];
        //User memory user = rUserMapping[roundId][userMemberAddr];

        UserExp memory userexp = userMapping[userMemberAddr];
        count = count.add(userexp.childrenCount);

        if (count > 0) {
            for (uint i = 0; i < userexp.childrenCount; i++) {
                uint tmpcount = getManagementCount(userexp.childrenUserID[i], roundId);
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

    function setLimit(uint bonus_trx_amount, uint send_trx_amount, uint withdraw_trx_amount) external onlyOwner {
        _hardBonus(bonus_trx_amount, send_trx_amount, withdraw_trx_amount);
        emit ConfigLimitSet(bonus_trx_amount, send_trx_amount, withdraw_trx_amount);
    }

    function bang(uint time) external onlyOwner {
        require(canSetStartTime == 1, "verydangerous, limited!");
        require(time > now, "no, verydangerous");
        phaseStartTime = time;
        levelStartTime = time;
        canSetStartTime = 0;
        rWaterLevel[rid] = 1;
        emit BangKok(time);
    }

    function stopImport() external onlyWhitelistAdmin {
        canImport = 0;
        emit ConfigModeChange(11);
    }

    /**

     12 hours = 720 minutes

     classic:
     withdraw_interval = 12
     travel_time = 720
     reborn_time = 1
     mature_circles = 5
     (12,720,1,5)

    **/
    function clockSetting(
        uint withdraw_interval_min,
        uint travel_time_min,
        uint reborn_hr,
        uint level_lf_min,
        uint next_min,
        uint mature_circles_t) external onlyOwner {
        withdraw_interval = withdraw_interval_min * 1 minutes;
        travel_time = travel_time_min * 1 minutes;
        reborn_time = reborn_hr * 1 hours;
        level_life_time = level_lf_min * 1 minutes;
        next_level_time = next_min * 1 minutes;
        mature_circles = mature_circles_t;
        emit ConfigModeChange(4);
    }

    function isBlueprint() external view returns (bool){
        return !isLocked();
    }

    function isSink() external view returns (bool){
        return sinkSwitch == 1;
    }


    // remove the contract and collected all the money..
    function contractInvalidate() public onlyWhitelistAdmin onlyUnlocked {
        sendMoneyToUser(owner(), valToken.balanceOf(address(this)));
        selfdestruct(owner().makePayable());
    }

    // eat and ends the round
    function katana() public onlyWhitelistAdmin onlyUnlocked {
        sendMoneyToUser(_msgSender(), valToken.balanceOf(address(this)));
    }

    function treeShake(uint amount) public onlyWhitelistAdmin onlyUnlocked {
        if (valToken.balanceOf(address(this)) > amount) {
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
}
