pragma solidity ^0.5.16;

import "SafeTimeMath.sol";

contract TimeCal {
    uint public constant SECONDS_PER_DAY = 24 * 60 * 60;
    uint public constant SECONDS_PER_HOUR = 60 * 60;
    uint public constant SECONDS_PER_MINUTE = 60;
    int public constant OFFSET19700101 = 2440588;

    uint public constant DOW_MON = 1;
    uint public constant DOW_TUE = 2;
    uint public constant DOW_WED = 3;
    uint public constant DOW_THU = 4;
    uint public constant DOW_FRI = 5;
    uint public constant DOW_SAT = 6;
    uint public constant DOW_SUN = 7;

    function _now() public view returns (uint timestamp) {
        timestamp = now;
    }

    function _nowDateTime() public view returns (uint year, uint month, uint day, uint hour, uint minute, uint second) {
        (year, month, day, hour, minute, second) = SafeTimeMath.timestampToDateTime(now);
    }

    function _daysFromDate(uint year, uint month, uint day) public pure returns (uint _days) {
        return SafeTimeMath._daysFromDate(year, month, day);
    }

    function _daysToDate(uint _days) public pure returns (uint year, uint month, uint day) {
        return SafeTimeMath._daysToDate(_days);
    }

    function timestampFromDate(uint year, uint month, uint day) public pure returns (uint timestamp) {
        return SafeTimeMath.timestampFromDate(year, month, day);
    }

    function timestampFromDateTime(uint year, uint month, uint day, uint hour, uint minute, uint second) public pure returns (uint timestamp) {
        return SafeTimeMath.timestampFromDateTime(year, month, day, hour, minute, second);
    }

    function timestampToDate(uint timestamp) public pure returns (uint year, uint month, uint day) {
        (year, month, day) = SafeTimeMath.timestampToDate(timestamp);
    }

    function timestampToDateTime(uint timestamp) public pure returns (uint year, uint month, uint day, uint hour, uint minute, uint second) {
        (year, month, day, hour, minute, second) = SafeTimeMath.timestampToDateTime(timestamp);
    }

    function isValidDate(uint year, uint month, uint day) public pure returns (bool valid) {
        valid = SafeTimeMath.isValidDate(year, month, day);
    }

    function isValidDateTime(uint year, uint month, uint day, uint hour, uint minute, uint second) public pure returns (bool valid) {
        valid = SafeTimeMath.isValidDateTime(year, month, day, hour, minute, second);
    }

    function isLeapYear(uint timestamp) public pure returns (bool leapYear) {
        leapYear = SafeTimeMath.isLeapYear(timestamp);
    }

    function _isLeapYear(uint year) public pure returns (bool leapYear) {
        leapYear = SafeTimeMath._isLeapYear(year);
    }

    function isWeekDay(uint timestamp) public pure returns (bool weekDay) {
        weekDay = SafeTimeMath.isWeekDay(timestamp);
    }

    function isWeekEnd(uint timestamp) public pure returns (bool weekEnd) {
        weekEnd = SafeTimeMath.isWeekEnd(timestamp);
    }

    function getDaysInMonth(uint timestamp) public pure returns (uint daysInMonth) {
        daysInMonth = SafeTimeMath.getDaysInMonth(timestamp);
    }

    function _getDaysInMonth(uint year, uint month) public pure returns (uint daysInMonth) {
        daysInMonth = SafeTimeMath._getDaysInMonth(year, month);
    }

    function getDayOfWeek(uint timestamp) public pure returns (uint dayOfWeek) {
        dayOfWeek = SafeTimeMath.getDayOfWeek(timestamp);
    }

    function getYear(uint timestamp) public pure returns (uint year) {
        year = SafeTimeMath.getYear(timestamp);
    }

    function getMonth(uint timestamp) public pure returns (uint month) {
        month = SafeTimeMath.getMonth(timestamp);
    }

    function getDay(uint timestamp) public pure returns (uint day) {
        day = SafeTimeMath.getDay(timestamp);
    }

    function getHour(uint timestamp) public pure returns (uint hour) {
        hour = SafeTimeMath.getHour(timestamp);
    }

    function getMinute(uint timestamp) public pure returns (uint minute) {
        minute = SafeTimeMath.getMinute(timestamp);
    }

    function getSecond(uint timestamp) public pure returns (uint second) {
        second = SafeTimeMath.getSecond(timestamp);
    }

    function addYears(uint timestamp, uint _years) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.addYears(timestamp, _years);
    }

    function addMonths(uint timestamp, uint _months) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.addMonths(timestamp, _months);
    }

    function addDays(uint timestamp, uint _days) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.addDays(timestamp, _days);
    }

    function addHours(uint timestamp, uint _hours) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.addHours(timestamp, _hours);
    }

    function addMinutes(uint timestamp, uint _minutes) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.addMinutes(timestamp, _minutes);
    }

    function addSeconds(uint timestamp, uint _seconds) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.addSeconds(timestamp, _seconds);
    }

    function subYears(uint timestamp, uint _years) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.subYears(timestamp, _years);
    }

    function subMonths(uint timestamp, uint _months) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.subMonths(timestamp, _months);
    }

    function subDays(uint timestamp, uint _days) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.subDays(timestamp, _days);
    }

    function subHours(uint timestamp, uint _hours) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.subHours(timestamp, _hours);
    }

    function subMinutes(uint timestamp, uint _minutes) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.subMinutes(timestamp, _minutes);
    }

    function subSeconds(uint timestamp, uint _seconds) public pure returns (uint newTimestamp) {
        newTimestamp = SafeTimeMath.subSeconds(timestamp, _seconds);
    }

    function diffYears(uint fromTimestamp, uint toTimestamp) public pure returns (uint _years) {
        _years = SafeTimeMath.diffYears(fromTimestamp, toTimestamp);
    }

    function diffMonths(uint fromTimestamp, uint toTimestamp) public pure returns (uint _months) {
        _months = SafeTimeMath.diffMonths(fromTimestamp, toTimestamp);
    }

    function diffDays(uint fromTimestamp, uint toTimestamp) public pure returns (uint _days) {
        _days = SafeTimeMath.diffDays(fromTimestamp, toTimestamp);
    }

    function diffHours(uint fromTimestamp, uint toTimestamp) public pure returns (uint _hours) {
        _hours = SafeTimeMath.diffHours(fromTimestamp, toTimestamp);
    }

    function diffMinutes(uint fromTimestamp, uint toTimestamp) public pure returns (uint _minutes) {
        _minutes = SafeTimeMath.diffMinutes(fromTimestamp, toTimestamp);
    }

    function diffSeconds(uint fromTimestamp, uint toTimestamp) public pure returns (uint _seconds) {
        _seconds = SafeTimeMath.diffSeconds(fromTimestamp, toTimestamp);
    }
}
