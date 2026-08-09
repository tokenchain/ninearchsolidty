pragma solidity ^0.5.8;
//made in 0.5.10 5a
contract LongIsland {
  uint ethWei = 1 ether;
  uint internal max_cap = 20;

  function _max() external view returns (uint) {
    return max_cap;
  }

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
  address private _owner;

  event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
  constructor () internal {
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

contract Mississauga {
  using SafeMath for *;
  //div 1000
  uint luckyRate = 1;
  uint luxuryRate = 1;
  uint finalPoolRate = 10;
  address private token_address = address(0x6a7D95C865a3323213ea59e5f38E9c93F0007705);

  function _sumRate() private view returns (uint){
    return luckyRate.add(luxuryRate).add(finalPoolRate);
  }

  function posBalance(uint256 balance) internal view returns (bool) {
    return balance > balance.mul(_sumRate()).div(1000);
  }

  function canSendMoney(uint256 money, uint256 balance) internal view returns (bool) {
    uint256 balance_actual = balance.sub(balance.mul(_sumRate()).div(1000));
    return money < balance_actual;
  }
  //canSendMoney(sendMoney, dat.balance)
  function leftMoneyCover(uint256 balance) internal view returns (uint256) {
    return balance.sub(balance.mul(_sumRate()).div(1000));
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

contract MasonicOriginal is Mississauga, LongIsland, PhiPhiIslands {

  using SafeMath for *;
  uint ethWei = 1 ether;
  address payable private devAddr = address(0x12D3C114dd98DA9E00E0F405d4BFD18DD2236eEd);
  address payable private provideReceivable = address(0x3375FB12164346e02905FB5c331f5829EB048096);

  event LimitChanged(uint a, uint b, uint c);
  event EndRound(uint a, uint b);

  struct User {
    uint id;
    address userAddress;
    uint freeAmount;
    uint freezeAmount;
    uint lineAmount;
    uint inviteAmount;
    uint dayBonusAmount;
    uint bonusAmount;
    uint level;
    uint lineLevel;
    uint resTime;
    uint investTimes;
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
    uint status; //0 receive, 1 stopped, 2 change index
  }

  struct Mikimoto {
    uint oneInvAmount;
    uint twoInvAmount;
    uint threeInvAmount;
  }

  uint startTime;
  uint lineStatus = 0; //0 - no need to enqueue orders, 1 - all orders are enqueued
  uint period = 1 days;
  uint uid = 0;
  uint rid = 1;
  uint bonusLimit = 15 ether;
  uint sendLimit = 100 ether;
  uint withdrawLimit = 15 ether;
  uint canImport = 1;
  uint canSetStartTime = 1;
  mapping(uint => uint) rInvestCount;
  mapping(uint => uint) rInvestMoney;
  mapping(uint => uint[]) lineArrayMapping;
  mapping(uint => mapping(address => User)) userRoundMapping;
  mapping(address => UserExp) userMapping;
  mapping(string => address) addressMapping;
  mapping(uint => address) indexMapping;
  mapping(uint => mapping(address => mapping(uint => Mikimoto))) userAwardDataMapping; //total 5 award data for each user id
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

  function nagoya(uint line) external onlyWhitelistAdmin {
    lineStatus = line;
  }

  function isLine() private view returns (bool) {
    return lineStatus != 0;
  }

  function ginza(address addr, uint status) external onlyWhitelistAdmin {
    require(status == 0 || status == 1 || status == 2, "bad parameter status");
    UserExp storage userins = userMapping[addr];
    userins.status = status;
  }

  function vegas(string memory inviteCode, string memory deViciCode) public isHuman() payable {
    require(canGoToVegas(), "no, try");
    require(msg.value >= 1 * ethWei && msg.value <= max_cap * ethWei, "between 1 and max cap");
    require(msg.value == msg.value.div(ethWei).mul(ethWei), "invalid invest value");

    UserExp storage userins = userMapping[_msgSender()];
    if (userins.id == 0) {
      require(!compareStr(inviteCode, "") && bytes(inviteCode).length == 6, "invalid invite code");
      address beCodeAddr = addressMapping[deViciCode];
      require(confirmInviteCode(deViciCode), "deViciCode not exist");
      require(beCodeAddr != _msgSender(), "beCodeAddr can't be self");
      require(!confirmInviteCode(inviteCode), "invite code is used");
      layUser(_msgSender(), inviteCode, deViciCode);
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
    if (isLine()) {
      lineArrayMapping[rid].push(user.id);
    } else {
      serviceFee(msg.value);
      countBonusMacau(user.userAddress);
    }
  }

  function importMember(address addr, string calldata inviteCode, string calldata deViciCode) external onlyWhitelistAdmin {
    require(canImport == 1, "import stopped");
    UserExp storage user = userMapping[addr];
    require(user.id == 0, "user already exists");
    require(!compareStr(inviteCode, ""), "empty invite code");
    if (uid != 0) {
      require(!compareStr(deViciCode, ""), "empty deViciCode");
    }
    address beCodeAddr = addressMapping[deViciCode];
    require(beCodeAddr != addr, "beCodeAddr can't be self");
    require(!confirmInviteCode(inviteCode), "invite code is used");
    layUser(addr, inviteCode, deViciCode);
  }

  function oxoxoex(uint start, uint end, uint isUserInLin) external onlyWhitelistAdmin {
    for (uint i = start; i <= end; i++) {
      uint _usrd = 0;
      if (isUserInLin == 0) {
        _usrd = lineArrayMapping[rid][i];
      } else {
        _usrd = i;
      }
      shinagawa(_usrd);
    }
  }

  function shinagawa(uint userId) private {
    address userAddr = indexMapping[userId];
    User storage user = userRoundMapping[rid][userAddr];
    //queued amount conversion
    if (user.freezeAmount == 0 && user.lineAmount >= 1 ether && user.lineAmount <= max_cap * ethWei) {
      user.freezeAmount = user.lineAmount;
      user.level = getLevel(user.freezeAmount);
      user.lineAmount = 0;
      serviceFee(user.freezeAmount);
      countBonusMacau(user.userAddress);
    }
  }

  function countBonusMacau(address userAddr) private {
    User storage user = userRoundMapping[rid][userAddr];
    if (user.id == 0) {
      return;
    }
    uint scale = inputRewardByLv(user.level);
    user.dayBonusAmount = user.freezeAmount.mul(scale).div(1000);
    user.investTimes = 0;
    UserExp memory userins = userMapping[userAddr];
    if (user.freezeAmount >= 1 ether && user.freezeAmount <= bonusLimit && userins.status == 0) {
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
      UserExp storage userins = userMapping[tmpUserAddr];
      User storage calUser = userRoundMapping[rid][tmpUserAddr];

      if (calUser.freezeAmount.add(calUser.freeAmount).add(calUser.lineAmount) == 0) {
        tmpReferrer = userins.deViciCode;
        continue;
      }

      uint referSc = generationMulbyLv(3, i);
      uint moneyResult = 0;
      if (money <= max_cap * ethWei) {
        moneyResult = money;
      } else {
        moneyResult = max_cap * ethWei;
      }

      if (referSc != 0) {
        uint moon = moneyResult.mul(shareSc).mul(referSc);
        moon = moon.div(1000).div(100);
        bakeCake(userins.userAddress, moon, calUser.rewardIndex, i);
      }
      tmpReferrer = userins.deViciCode;
    }
  }

  function bakeCake(address userAddr, uint dayInvAmount, uint rewardIndex, uint times) private {
    for (uint i = 0; i < 5; i++) {
      Mikimoto storage awData = userAwardDataMapping[rid][userAddr][rewardIndex.add(i)];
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
  //once a day dividends release
  function faucet(uint start, uint end) external onlyWhitelistAdmin {
    for (uint i = start; i <= end; i++) {
      address userAddr = indexMapping[i];
      User storage user = userRoundMapping[rid][userAddr];
      UserExp memory userins = userMapping[userAddr];
      if (now.sub(user.lastRwTime) <= 12 hours) {
        continue;
      }
      if (userins.status == 1) {
        user.rewardIndex = user.rewardIndex.add(1);
        continue;
      }
      user.lastRwTime = now;
      uint bonusSend = 0;
      if (user.id != 0 && user.freezeAmount >= 1 ether && user.freezeAmount <= bonusLimit) {
        if (user.investTimes < 5) {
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
        Mikimoto memory awData = userAwardDataMapping[rid][userAddr][user.rewardIndex];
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
    /* if (sendMoney >= address(this).balance) {
       return (false, address(this).balance);
     } else {
       return (true, sendMoney);
     }*/
    uint256 bal_final = address(this).balance;
    if (posBalance(bal_final)) {
      if (!canSendMoney(sendMoney, bal_final)) {
        if (posBalance(bal_final)) {
          return (false, leftMoneyCover(bal_final));
        } else {
          return (false, 0);
        }
      } else {
        return (true, sendMoney);
      }
    } else {
      return (false, 0);
    }
  }

  function serviceFee(uint amount) private {
    devAddr.transfer(amount.div(25));
  }

  function sendMoneyToUser(address payable receivable, uint money) private {
    if (money > 0) {
      receivable.transfer(money);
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
  function layUser(address u, string memory inviteCode, string memory deViciCode) private {
    UserExp storage userins = userMapping[u];
    uid++;
    userins.id = uid;
    userins.userAddress = u;
    userins.inviteCode = inviteCode;
    userins.deViciCode = deViciCode;
    addressMapping[inviteCode] = u;
    indexMapping[uid] = u;
  }

  function shenzhen() public view returns (uint, uint, uint, uint, uint, uint, uint, uint, uint, uint, uint, uint) {
    return (
    rid,
    uid,
    startTime,
    rInvestCount[rid],
    rInvestMoney[rid],
    bonusLimit,
    sendLimit,
    withdrawLimit,
    canImport,
    lineStatus,
    lineArrayMapping[rid].length,
    canSetStartTime
    );
  }

  function getUserByAddress(address addr, uint roundId) public view returns (uint[14] memory info, string memory inviteCode, string memory deViciCode) {
    require(isWhitelistAdmin(_msgSender()) || _msgSender() == addr, "Permission denied for view user's privacy");

    if (roundId == 0) {
      roundId = rid;
    }

    UserExp memory userins = userMapping[addr];
    User memory user = userRoundMapping[roundId][addr];
    info[0] = userins.id;
    info[1] = user.lineAmount;
    info[2] = user.freeAmount;
    info[3] = user.freezeAmount;
    info[4] = user.inviteAmount;
    info[5] = user.bonusAmount;
    info[6] = user.lineLevel;
    info[7] = user.dayBonusAmount;
    info[8] = user.rewardIndex;
    info[9] = user.investTimes;
    info[10] = user.level;
    uint grantAmount = 0;
    if (user.id > 0 && user.freezeAmount >= 1 ether && user.freezeAmount <= bonusLimit && user.investTimes < 5 && userins.status != 1) {
      grantAmount += user.dayBonusAmount;
    }
    if (userins.status == 0) {
      Mikimoto memory awData = userAwardDataMapping[rid][user.userAddress][user.rewardIndex];
      uint lineAmount = user.freezeAmount.add(user.freeAmount).add(user.lineAmount);
      if (lineAmount >= 1 ether) {
        grantAmount += enqueuedCreditAmount(lineAmount, user, awData);
      }
    }
    info[11] = grantAmount;
    info[12] = user.lastRwTime;
    info[13] = userins.status;

    return (info, userins.inviteCode, userins.deViciCode);
  }

  function enqueuedCreditAmount(uint lineAmount, User memory uMser, Mikimoto memory uMDat) private view returns (uint){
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

  function getUserAddressById(uint id) public view returns (address) {
    require(isWhitelistAdmin(_msgSender()), "Permission denied");
    return indexMapping[id];
  }

  function getLineUserId(uint index, uint rouId) public view returns (uint) {
    require(isWhitelistAdmin(_msgSender()), "Permission denied");
    if (rouId == 0) {
      rouId = rid;
    }
    return lineArrayMapping[rid][index];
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

  function hongkong(uint time) external onlyOwner {
    require(canSetStartTime == 1, "verydangerous, limited!");
    require(time > now, "no, verydangerous");
    startTime = time;
    canSetStartTime = 0;
  }

  function stopImport() external onlyOwner {
    canImport = 0;
  }

  function _setCap(uint v) external onlyWhitelistAdmin {
    require(v >= 1, "should be positive");
    max_cap = v;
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

  function mod(uint256 a, uint256 b) internal pure returns (uint256) {
    require(b != 0, "mod zero");
    return a % b;
  }

  function min(uint256 a, uint256 b) internal pure returns (uint256) {
    return a > b ? b : a;
  }

  function sq(uint256 x) internal pure returns (uint256)
  {
    return (mul(x, x));
  }

  function sqrt(uint256 x) internal pure returns (uint256 y)
  {
    uint256 z = ((add(x, 1)) / 2);
    y = x;
    while (z < y)
    {
      y = z;
      z = ((add((x / z), z)) / 2);
    }
  }

  function pwr(uint256 x, uint256 y) internal pure returns (uint256)
  {
    if (x == 0) return (0);
    else if (y == 0) return (1);
    else {
      uint256 z = x;
      for (uint256 i = 1; i < y; i++) z = mul(z, x);
      return (z);
    }
  }
}
