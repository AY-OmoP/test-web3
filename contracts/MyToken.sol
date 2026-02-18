// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";

contract MultiTokenSavings {
    using SafeMath for uint256;

    struct UserSavings {
        uint256 etherBalance;
        mapping(address => uint256) tokenBalances;
    }

    mapping(address => UserSavings) public userSavings;

    function depositEther() external payable {
        userSavings[msg.sender].etherBalance = userSavings[msg.sender].etherBalance.add(msg.value);
    }

    function depositToken(address tokenAddress) external {
        IERC20 token = IERC20(tokenAddress);
        token.transferFrom(msg.sender, address(this), token.balanceOf(msg.sender));
        userSavings[msg.sender].tokenBalances[tokenAddress] = token.balanceOf(address(this));
    }

    function withdrawEther(uint256 amount) external {
        require(userSavings[msg.sender].etherBalance >= amount, "Insufficient ether balance");
        userSavings[msg.sender].etherBalance = userSavings[msg.sender].etherBalance.sub(amount);
        payable(msg.sender).transfer(amount);
    }

    function withdrawToken(address tokenAddress, uint256 amount) external {
        require(userSavings[msg.sender].tokenBalances[tokenAddress] >= amount, "Insufficient token balance");
        userSavings[msg.sender].tokenBalances[tokenAddress] = userSavings[msg.sender].tokenBalances[tokenAddress].sub(amount);
        IERC20(tokenAddress).transfer(msg.sender, amount);
    }

    function getEtherBalance(address user) external view returns (uint256) {
        return userSavings[user].etherBalance;
    }

    function getTokenBalance(address user, address tokenAddress) external view returns (uint256) {
        return userSavings[user].tokenBalances[tokenAddress];
    }
}