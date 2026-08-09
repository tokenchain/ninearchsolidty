pragma solidity ^0.4.0;

contract IMode {
  function getRecommendScaleBylevelandTim(uint level, uint times) public view returns (uint);

  function compareStr(string memory _str, string memory str) public view returns (bool);

  function getLineLevel(uint value) public view returns (uint);

  function getScBylevel(uint level) public view returns (uint);

  function getFireScBylevel(uint level) public view returns (uint);

  function getlevel(uint value) public view returns (uint);
}
