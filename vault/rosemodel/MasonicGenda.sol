pragma solidity ^0.5.0;
import "./Mississauga.sol";

contract LongIsland {
  uint internal ethWei = 1 ether;
  uint internal max_cap = 20;
  uint internal bonusLimit = 20 ether;
  uint internal sendLimit = 100 ether;
  uint internal withdrawLimit = 20 ether;

  function getLevel(uint value) public view returns (uint) {
    if (value >= 1 * ethWei && value <= 6 * ethWei) {
      return 1;
    }
    if (value >= 7 * ethWei && value <= 13 * ethWei) {
      return 2;
    }
    if (value >= 14 * ethWei && value <= max_cap * ethWei) {
      return 3;
    }
    return 0;
  }

  function getEmc(uint value) public view returns (uint) {
    if (value >= 1 * ethWei && value <= 6 * ethWei) {
      return 1;
    }
    if (value >= 7 * ethWei && value <= 13 * ethWei) {
      return 7;
    }
    if (value >= 14 * ethWei && value <= max_cap * ethWei) {
      return 3;
    }
    return 0;
  }

  function getNodeLevel(uint value) public view returns (uint) {
    if (value >= 1 * ethWei && value <= 6 * ethWei) {
      return 1;
    }
    if (value >= 7 * ethWei && value <= 13 * ethWei) {
      return 2;
    }
    if (value >= 14 * ethWei) {
      return 3;
    }
    return 0;
  }

  //input amount reward multiplier
  function inputRewardByLv(uint level) public pure returns (uint) {
    if (level == 1) {
      return 5;
    }
    if (level == 2) {
      return 7;
    }
    if (level == 3) {
      return 10;
    }
    return 0;
  }
  //node reward multiplier
  function nodeRewardbyLv(uint level) public pure returns (uint) {
    if (level == 1) {
      return 3;
    }
    if (level == 2) {
      return 6;
    }
    if (level == 3) {
      return 10;
    }
    return 0;
  }
  //generation level and my level
  function generationMulbyLv(uint level, uint times) public pure returns (uint){
    if (level == 1 && times == 1) {
      return 50;
    }
    if (level == 2 && times == 1) {
      return 70;
    }
    if (level == 2 && times == 2) {
      return 50;
    }
    if (level == 3) {
      if (times == 1) {
        return 100;
      }
      if (times == 2) {
        return 70;
      }
      if (times == 3) {
        return 50;
      }
      if (times >= 4 && times <= 10) {
        return 10;
      }
      if (times >= 11 && times <= 20) {
        return 5;
      }
      if (times >= 21) {
        return 1;
      }
    }
    return 0;
  }

  function compareStr(string memory _str, string memory str) public pure returns (bool) {
    if (keccak256(abi.encodePacked(_str)) == keccak256(abi.encodePacked(str))) {
      return true;
    }
    return false;
  }

}

contract Ownable {
  address internal _owner;

  event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
  constructor () internal{
    _owner = _msgSender();
  }

  function _msgSender() internal view returns (address) {
    return msg.sender;
  }

  function _msgSenderReceivable() internal view returns (address payable) {
    address payable receivable = address(uint160(msg.sender));
    return receivable;
  }

  modifier onlyOwner() {
    require(isOwner(), "Ownable: caller is not the owner");
    _;
  }
  function isOwner() public view returns (bool) {
    return _msgSender() == _owner;
  }

  function transferOwnership(address newOwner) public onlyOwner {
    require(newOwner != address(0), "Ownable: new owner is the zero address");
    _owner = newOwner;
    emit OwnershipTransferred(_owner, newOwner);
  }

  function owner() public view returns (address){
    return _owner;
  }
}


contract PhiPhiIslands is Ownable {
  using Roles for Roles.Role;

  Roles.Role private _whitelistAdmins;

  constructor () internal {
  }

  modifier onlyWhitelistAdmin() {
    require(isWhitelistAdmin(_msgSender()) || isOwner(), "WhitelistAdminRole: caller does not have the WhitelistAdmin role");
    _;
  }

  function isWhitelistAdmin(address account) public view returns (bool) {
    return _whitelistAdmins.has(account) || isOwner();
  }

  function addWhitelistAdmin(address account) public onlyOwner {
    _whitelistAdmins.add(account);
  }

  function removeWhitelistAdmin(address account) public onlyOwner {
    _whitelistAdmins.remove(account);
  }
}

contract MasonicGenda is Mississauga, LongIsland, PhiPhiIslands {

  using SafeMath for *;
  uint ethWei = 1 ether;
  address payable internal devAddr = address(0x12D3C114dd98DA9E00E0F405d4BFD18DD2236eEd);
  address payable internal provideReceivable = address(0x3375FB12164346e02905FB5c331f5829EB048096);

  event LimitChanged(uint a, uint b, uint c);
  event EndRound(uint a, uint b);
  event ClockTower(address d1, address d2, uint a, uint b);
  event NotEnoughToSend(address d1, uint d2);
  event ReleaseSignal(uint amount);
  event PreEnd(address lastlucky);
  event ExchangeSuccess(address boss, address target, address buyer, uint commission);

  struct User {
    uint id;
    address userAddress;
    uint freeAmount;
    uint freezeAmount;
    uint lineAmount;
    uint inviteAmount;
    uint dayBonusAmount;
    uint bonusAmount;
    uint keyAmount;
    uint level;
    uint lineLevel;
    uint resTime;
    uint investTimes;
    uint swapExchangeAmount; // set swap sale value in eth full
    string inviteCode;
    string deViciCode;
    uint rewardIndex;
    uint lastRwTime;
  }

  struct UserExp {
    uint id;
    address userAddress;
    string inviteCode;
    string deViciCode;
    uint exchangeStatus; //0 not for sale, 1 for sale
    uint status; //0 receive, 1 stopped, 2 change index
  }

  struct GiftBox {
    uint oneInvAmount;
    uint twoInvAmount;
    uint threeInvAmount;
  }

  uint startTime;
  uint lineStatus = 0; //0 - no need to enqueue orders, 1 - all orders are enqueued
  uint period = 1 days;
  uint uid = 0;
  uint rid = 1;
  uint canImport = 1;
  uint canSetStartTime = 1;
  uint testing = 1;
  uint travel_time = 12 minutes;
  uint mature_circles = 5;
  mapping(uint => uint) rInvestCount;
  mapping(uint => uint) rInvestMoney;
  mapping(uint => uint) rPrizeFerrari;
  mapping(uint => uint[]) lineArrayMapping;
  mapping(uint => uint[]) depositOrderArrMap;
  mapping(uint => mapping(address => User)) userRoundMapping;
  mapping(address => UserExp) userMapping;
  mapping(string => address) addressMapping;
  mapping(uint => address) indexMapping;
  mapping(uint => mapping(address => mapping(uint => GiftBox))) userAwardDataMapping; //total 5 award data for each user id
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

  function canGoToVegas() public view returns (bool) {
    return startTime != 0 && now > startTime;
  }

  function isLine() private view returns (bool) {
    return lineStatus != 0;
  }
  //select the person for each time frame interval
  function election() external view returns (address){
    uint depositInvestorLen = depositOrderArrMap[rid].length;
    address report = address(0);
    for (uint i = depositInvestorLen; i > 0; i--) {
      address address_min = address(depositOrderArrMap[rid][i]);
      if (capReached(address_min)) {
        report = address_min;
        break;
      }
    }
    return report;
  }
  //give ONE key for this member
  function creditKey(address member) external onlyWhitelistAdmin returns (bool) {
    User storage user_pu = userRoundMapping[rid][member];
    user_pu.keyAmount = user_pu.keyAmount.add(1);
    return true;
  }
  //change status of the member
  function ginza(address addr, uint status) external onlyWhitelistAdmin {
    require(status == 0 || status == 1 || status == 2, "bad parameter status");
    UserExp storage _us = userMapping[addr];
    _us.status = status;
  }
  //enter the game and register user with code and invite code
  function vegas(string memory inviteCode, string memory deViciCode) public isHuman() payable {
    require(canGoToVegas(), "no, try");
    uint cap = max_cap.mul(ethWei);
    require(msg.value >= 1 * ethWei && msg.value <= cap, "between 1 and max cap");
    require(msg.value == msg.value.div(ethWei).mul(ethWei), "invalid invest value");

    UserExp storage userins = userMapping[_msgSender()];
    if (userins.id == 0) {
      require(!compareStr(inviteCode, "") && bytes(inviteCode).length == 6, "invalid invite code");
      address beCodeAddr = addressMapping[deViciCode];
      require(confirmInviteCode(deViciCode), "deViciCode not exist");
      require(beCodeAddr != _msgSender(), "beCodeAddr can't be self");
      require(!confirmInviteCode(inviteCode), "invite code is used");
      registerUserStatus(_msgSender(), inviteCode, deViciCode);
    }
    uint investAmount;
    uint lineAmount;
    if (isLine()) {
      lineAmount = msg.value;
    } else {
      investAmount = msg.value;
    }
    User storage user = userRoundMapping[rid][_msgSender()];
    if (user.id != 0) {
      require(user.freezeAmount.add(user.lineAmount) == 0, "only once invest");
      user.freezeAmount = investAmount;
      user.lineAmount = lineAmount;
      user.level = getLevel(user.freezeAmount);
      user.lineLevel = getNodeLevel(user.freezeAmount.add(user.freeAmount).add(user.lineAmount));
    } else {
      user.id = userins.id;
      user.userAddress = _msgSender();
      user.freezeAmount = investAmount;
      user.level = getLevel(investAmount);
      user.lineAmount = lineAmount;
      user.lineLevel = getNodeLevel(user.freezeAmount.add(user.freeAmount).add(user.lineAmount));
      user.inviteCode = userins.inviteCode;
      user.deViciCode = userins.deViciCode;
    }
    rInvestCount[rid] = rInvestCount[rid].add(1);
    rInvestMoney[rid] = rInvestMoney[rid].add(msg.value);
    depositOrderArrMap[rid].push(user.id);
    if (isLine()) {
      lineArrayMapping[rid].push(user.id);
    } else {
      serviceFee(msg.value);
      giveDailyBonus(user.userAddress);
      uint dex_amount = user.freezeAmount.add(user.freeAmount).add(user.lineAmount);
      if (basic_balance_reqs(rInvestMoney[rid], address(this).balance) && dex_amount >= cap) {
        emit ClockTower(_msgSender(), address(block.coinbase), now, block.number);
      }
    }
  }

  function capReached(address che) public view returns (bool){
    User storage ssuser = userRoundMapping[rid][che];
    uint dex_amount = ssuser.freezeAmount.add(ssuser.freeAmount).add(ssuser.lineAmount);
    uint cap = max_cap.mul(ethWei);
    if (dex_amount > cap) {
      return true;
    } else {
      return false;
    }
  }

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

  function linedeposit(uint start, uint end) public onlyWhitelistAdmin {
    //require(start >= 1, "invalid start index");
    for (uint i = start; i <= end; i++) {
      uint mid = 0;
      if (isLine()) {
        mid = lineArrayMapping[rid][i];
      } else {
        mid = i;
      }
      address userAddr = indexMapping[mid];
      User storage user = userRoundMapping[rid][userAddr];
      uint cap = max_cap.mul(ethWei);
      //queued amount conversion
      if (user.freezeAmount == 0 && user.lineAmount >= 1 ether && user.lineAmount <= cap) {
        user.freezeAmount = user.lineAmount;
        user.level = getLevel(user.freezeAmount);
        user.lineAmount = 0;
        serviceFee(user.freezeAmount);
        giveDailyBonus(user.userAddress);
      }
    }
  }

  function giveDailyBonus(address userAddr) private {
    User storage user = userRoundMapping[rid][userAddr];
    if (user.id == 0) {
      return;
    }
    uint scale = inputRewardByLv(user.level);
    user.dayBonusAmount = user.freezeAmount.mul(scale).div(1000);
    user.investTimes = 0;
    UserExp memory useStatus = userMapping[userAddr];
    if (user.freezeAmount >= 1 ether && user.freezeAmount <= bonusLimit && useStatus.status == 0) {
      timeTravel(user.deViciCode, user.freezeAmount, scale);
    }
  }

  function timeTravel(string memory deViciCode, uint money, uint shareSc) private {
    string memory tmpReferrer = deViciCode;
    for (uint i = 1; i <= 25; i++) {
      if (compareStr(tmpReferrer, "")) {
        break;
      }
      address tmpUserAddr = addressMapping[tmpReferrer];
      UserExp storage useStatus = userMapping[tmpUserAddr];
      User storage calUser = userRoundMapping[rid][tmpUserAddr];

      if (calUser.freezeAmount.add(calUser.freeAmount).add(calUser.lineAmount) == 0) {
        tmpReferrer = useStatus.deViciCode;
        continue;
      }

      uint referSc = generationMulbyLv(3, i);
      uint moneyResult = 0;
      uint cap = max_cap.mul(ethWei);

      if (money <= cap) {
        moneyResult = money;
      } else {
        moneyResult = cap;
      }

      if (referSc != 0) {
        uint moon = moneyResult.mul(shareSc).mul(referSc);
        moon = moon.div(1000).div(100);
        bakeCake(useStatus.userAddress, moon, calUser.rewardIndex, i);
      }
      tmpReferrer = useStatus.deViciCode;
    }
  }

  function bakeCake(address userAddr, uint dayInvAmount, uint rewardIndex, uint times) private {
    for (uint i = 0; i < mature_circles; i++) {
      GiftBox storage awData = userAwardDataMapping[rid][userAddr][rewardIndex.add(i)];
      if (times == 1) {
        awData.oneInvAmount += dayInvAmount;
      } else if (times == 2) {
        awData.twoInvAmount += dayInvAmount;
      } else {
        awData.threeInvAmount += dayInvAmount;
      }
    }
  }

  function seattle() public isHuman() {//settle the money from the investor principle
    require(canGoToVegas(), "no try");
    User storage user = userRoundMapping[rid][_msgSender()];
    require(user.id != 0, "user not exist");
    uint sendMoney = user.freeAmount + user.lineAmount;
    bool isEnough = false;
    uint resultMoney = 0;
    (isEnough, resultMoney) = isEnoughBalance(sendMoney);
    if (resultMoney > 0 && resultMoney <= withdrawLimit) {
      sendMoneyToUser(_msgSenderReceivable(), resultMoney);
      user.freeAmount = 0;
      user.lineAmount = 0;
      user.lineLevel = getNodeLevel(user.freezeAmount);
    }
  }
  //standard release each 12 hours and only 5 times
  function faucet(uint start, uint end) external onlyWhitelistAdmin {
    require(start >= 1, "invalid start index");
    for (uint i = start; i <= end; i++) {
      address userAddr = indexMapping[i];
      User storage user = userRoundMapping[rid][userAddr];
      UserExp memory userins = userMapping[userAddr];
      if (now.sub(user.lastRwTime) <= travel_time) {
        continue;
      }
      if (userins.status == 1) {
        user.rewardIndex = user.rewardIndex.add(1);
        continue;
      }
      user.lastRwTime = now;
      uint bonusSend = 0;
      if (user.id != 0 && user.freezeAmount >= 1 ether && user.freezeAmount <= bonusLimit) {
        if (user.investTimes < mature_circles) {
          bonusSend += user.dayBonusAmount;
          user.bonusAmount = user.bonusAmount.add(bonusSend);
          user.investTimes = user.investTimes.add(1);
        } else {
          user.freeAmount = user.freeAmount.add(user.freezeAmount);
          user.freezeAmount = 0;
          user.dayBonusAmount = 0;
          user.level = 0;
        }
      }
      uint lineAmount = user.freezeAmount.add(user.freeAmount).add(user.lineAmount);
      if (lineAmount < 1 ether || lineAmount > withdrawLimit) {
        user.rewardIndex = user.rewardIndex.add(1);
        continue;
      }
      uint inviteSend = 0;
      if (userins.status == 0) {
        GiftBox memory awData = userAwardDataMapping[rid][userAddr][user.rewardIndex];
        user.rewardIndex = user.rewardIndex.add(1);
        inviteSend += enqueuedCreditAmount(lineAmount, user, awData);
      } else if (userins.status == 2) {
        user.rewardIndex = user.rewardIndex.add(1);
      }

      if (bonusSend.add(inviteSend) <= sendLimit) {
        user.inviteAmount = user.inviteAmount.add(inviteSend);
        bool isEnough = false;
        uint resultMoney = 0;
        (isEnough, resultMoney) = isEnoughBalance(bonusSend.add(inviteSend));
        if (resultMoney > 0) {
          uint sweat = resultMoney.div(10);
          sendMoneyToUser(provideReceivable, sweat);
          resultMoney = resultMoney.sub(sweat);
          address payable userReceivable = address(uint160(userAddr));
          sendMoneyToUser(userReceivable, resultMoney);
        }
      }
    }
  }

  function isEnoughBalance(uint sendMoney) private view returns (bool, uint){
    uint256 bal = address(this).balance;
    if (!ensure_money_sendable(sendMoney, bal, rPrizeFerrari[rid])) {
      if (positiveBalance(bal, rPrizeFerrari[rid])) {
        uint256 cover_amount = residual_cover(bal, rPrizeFerrari[rid]);
        return (false, cover_amount);
      } else {
        return (false, 0);
      }
    } else {
      return (true, sendMoney);
    }
  }

  function releaseDiamonds(address m1, address m2, address[] calldata luck_members) external onlyWhitelistAdmin {
    uint granted_amount = rPrizeFerrari[rid].mul(60).div(100);
    address payable rec_1 = address(uint160(m1));
    address payable rec_2 = address(uint160(m2));
    uint total_people = luck_members.length;
    uint actual = address(this).balance;
    if (actual > granted_amount) {
      if (granted_amount > 1 ether) {
        uint plane = 0;
        uint house = 0;
        uint ferrari = 0;
        (plane, house, ferrari) = distribute_diamonds(granted_amount);
        sendMoneyToUser(rec_1, plane);
        sendMoneyToUser(rec_2, house);
        //list of people should be released
        if (total_people > 0) {
          for (uint m = 0; m < total_people; m++) {
            address payable s = address(uint160(luck_members[m]));
            uint fair_amount = ferrari.div(total_people);
            sendMoneyToUser(s, fair_amount);
            emit ReleaseSignal(fair_amount);
          }
        }
        rPrizeFerrari[rid] = rPrizeFerrari[rid] - granted_amount;
        emit ReleaseSignal(plane);
        emit ReleaseSignal(house);
      } else if (granted_amount > 0 ether) {
        sendMoneyToUser(rec_1, granted_amount);
        emit ReleaseSignal(granted_amount);
      } else {
        emit ReleaseSignal(0);
      }
    } else {
      sendMoneyToUser(rec_1, actual);
      emit ReleaseSignal(actual);
      emit PreEnd(m1);
    }
  }

  function serviceFee(uint amount) private {
    uint current_amount = rPrizeFerrari[rid];
    uint grand_prize = 0;
    uint service_fee = 0;
    (grand_prize, service_fee) = faucet_pool_split(amount);
    rPrizeFerrari[rid] = current_amount.add(grand_prize);
    sendMoneyToUser(devAddr, service_fee);
  }

  function sendMoneyToUser(address payable receivable, uint money) private {
    if (money > 0) {
      receivable.transfer(money);
    } else {
      emit NotEnoughToSend(receivable, money);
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
  function registerUserStatus(address u, string memory inviteCode, string memory deViciCode) private {
    UserExp storage userins = userMapping[u];
    uid++;
    userins.id = uid;
    userins.userAddress = u;
    userins.inviteCode = inviteCode;
    userins.deViciCode = deViciCode;
    addressMapping[inviteCode] = u;
    indexMapping[uid] = u;
  }

  function shenzhen() public view returns (uint, uint, uint, uint, uint, uint, uint, uint, uint, uint, uint, uint, uint, uint) {
    uint sum_history = 0;
    for (uint k = rid; k > 0; k--) {
      sum_history = sum_history + rInvestMoney[k];
    }
    return (
    rid, //0
    uid, //1
    startTime, //2
    rInvestCount[rid], //3
    rInvestMoney[rid], //4
    sum_history, //5
    bonusLimit, //6
    sendLimit, //7
    withdrawLimit, //8
    canImport, //9
    lineStatus, //10
    lineArrayMapping[rid].length, //11
    canSetStartTime, //12
    rPrizeFerrari[rid] //13
    );
  }

  function getUserByAddress(address member, uint roundId) external view returns (uint[17] memory info, string memory inviteCode, string memory deViciCode) {
    require(isWhitelistAdmin(_msgSender()) || _msgSender() == member, "Permission denied for view user's privacy");
    uint rroundid = 0;
    if (roundId == 0) {
      rroundid = rid;
    }
    UserExp memory statusP = userMapping[member];
    User memory user = userRoundMapping[rroundid][member];
    info[0] = statusP.id;
    info[1] = user.lineAmount;
    info[2] = user.freeAmount;
    info[3] = user.freezeAmount;
    info[4] = user.inviteAmount;
    info[5] = user.bonusAmount;
    info[6] = user.keyAmount;
    info[7] = user.lineLevel;
    info[8] = user.dayBonusAmount;
    info[9] = user.rewardIndex;
    info[10] = user.investTimes;
    info[11] = user.level;
    uint grantAmount = 0;

    if (user.id > 0 && user.freezeAmount >= 1 ether && user.freezeAmount <= bonusLimit && user.investTimes < 5 && statusP.status != 1) {
      grantAmount += user.dayBonusAmount;
    }

    if (statusP.status == 0) {
      GiftBox memory awData = userAwardDataMapping[rid][user.userAddress][user.rewardIndex];
      uint lineAmount = user.freezeAmount.add(user.freeAmount).add(user.lineAmount);
      if (lineAmount >= 1 ether) {
        grantAmount += enqueuedCreditAmount(lineAmount, user, awData);
      }
    }

    info[12] = grantAmount;
    info[13] = user.lastRwTime;
    info[14] = statusP.status;
    info[15] = user.swapExchangeAmount;
    info[16] = statusP.exchangeStatus;

    return (info, statusP.inviteCode, statusP.deViciCode);
  }


  function enqueuedCreditAmount(uint lineAmount, User memory uMser, GiftBox memory uMDat) private view returns (uint){
    uint inviteSend = 0;
    uint lineValue = lineAmount.div(ethWei);
    if (lineValue >= max_cap) {
      inviteSend += uMDat.threeInvAmount;
    } else {
      if (uMser.lineLevel == 1 && lineAmount >= 1 ether && uMDat.oneInvAmount > 0) {
        inviteSend += uMDat.oneInvAmount.div(max_cap).mul(lineValue).div(2);
      }
      if (uMser.lineLevel == 2 && lineAmount >= 6 ether && (uMDat.oneInvAmount > 0 || uMDat.twoInvAmount > 0)) {
        inviteSend += uMDat.oneInvAmount.div(max_cap).mul(lineValue).mul(7).div(10);
        inviteSend += uMDat.twoInvAmount.div(max_cap).mul(lineValue).mul(5).div(7);
      }
      if (uMser.lineLevel == 3 && lineAmount >= 14 ether && uMDat.threeInvAmount > 0) {
        inviteSend += uMDat.threeInvAmount.div(max_cap).mul(lineValue);
      }
      if (uMser.lineLevel < 3) {
        uint conShare = nodeRewardbyLv(uMser.lineLevel);
        inviteSend = inviteSend.mul(conShare).div(10);
      }
    }
    return inviteSend;
  }

  function nagoya(uint line) external onlyWhitelistAdmin {
    lineStatus = line;
  }

  function getUserAddressById(uint id) external onlyWhitelistAdmin view returns (address) {
    return indexMapping[id];
  }

  function getLineUserId(uint index, uint rouId) external onlyWhitelistAdmin view returns (uint) {
    require(index >= 1, "invalid index");
    uint rroundid = 0;
    if (rouId == 0) {
      rroundid = rid;
    }
    return lineArrayMapping[rroundid][index];
  }

  function endRound() external onlyOwner {
    require(address(this).balance < 1 ether, "contract balance must be lower than 1 ether");
    rid++;
    startTime = now.add(period).div(1 days).mul(1 days);
    canSetStartTime = 1;
    emit EndRound(rid, startTime);
  }

  function setLimit(uint bonusLi, uint sendLi, uint withdrawLi) external onlyOwner {
    require(bonusLi >= 15 ether && sendLi >= 100 ether && withdrawLi >= 15 ether, "invalid amount");
    bonusLimit = bonusLi;
    sendLimit = sendLi;
    withdrawLimit = withdrawLi;
    emit LimitChanged(bonusLi, sendLi, withdrawLi);
  }

  function bang(uint time) external onlyOwner {
    require(canSetStartTime == 1, "verydangerous, limited!");
    require(time > now, "no, verydangerous");
    startTime = time;
    canSetStartTime = 0;
  }

  function stopImport() external onlyOwner {
    canImport = 0;
  }

  function endTest() external onlyOwner {
    testing = 0;
  }

  function stdCircle() external onlyOwner {
    travel_time = 12 hours;
    mature_circles = 5;
  }

  function isBlueprint() external view returns (bool){
    return testing == 1;
  }

  function whatTime() external view returns (uint){
    return now;
  }

  function contractInvalidate() public onlyOwner {
    require(testing == 1, "contract is finalized.");
    selfdestruct(_owner);
  }

  function contractExists(address contractc) public view returns (bool) {
    uint size;
    assembly {
      size := extcodesize(contractc)
    }
    return size > 0;
  }

  function fwmode() public onlyOwner {
    require(testing == 1, "contract is finalized.");
    forceCap(15);
    disable_end_prize();
  }

  function forceFerrari(uint k) external onlyOwner {
    if (canImport == 1) {
      rPrizeFerrari[rid] = k;
    }
  }

  function forceCap(uint v) public onlyOwner {
    require(v >= 14, "should be positive and bigger than 14");
    max_cap = v;
    bonusLimit = v.mul(ethWei);
  }

  function adminFee(uint a, uint b) external onlyOwner {
    setAdminFee(a, b);
  }

  function par(uint a) external onlyOwner {
    setPar(a);
  }

}

library SafeMath {
  function mul(uint256 a, uint256 b) internal pure returns (uint256) {
    if (a == 0) {
      return 0;
    }
    uint256 c = a * b;
    require(c / a == b, "mul overflow");
    return c;
  }

  function div(uint256 a, uint256 b) internal pure returns (uint256) {
    require(b > 0, "div zero");
    uint256 c = a / b;
    return c;
  }

  function sub(uint256 a, uint256 b) internal pure returns (uint256) {
    require(b <= a, "lower sub bigger");
    uint256 c = a - b;
    return c;
  }

  function add(uint256 a, uint256 b) internal pure returns (uint256) {
    uint256 c = a + b;
    require(c >= a, "overflow");
    return c;
  }

}

library Roles {
  struct Role {
    mapping(address => bool) bearer;
  }

  function add(Role storage role, address account) internal {
    require(!has(role, account), "Roles: account already has role");
    role.bearer[account] = true;
  }

  function remove(Role storage role, address account) internal {
    require(has(role, account), "Roles: account does not have role");
    role.bearer[account] = false;
  }

  function has(Role storage role, address account) internal view returns (bool) {
    require(account != address(0), "Roles: account is the zero address");
    return role.bearer[account];
  }
}
