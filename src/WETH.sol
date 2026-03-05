// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract WETH is ERC20, ReentrancyGuard {

    mapping(address => uint256) private _reserves;

    constructor() ERC20("Wrapped Ether", "WETH") {}

    function _deposit(address user, uint256 amount) internal {
        _mint(user, amount);
        _reserves[user] += amount;
    }

    function mint() external payable nonReentrant {
        require(msg.value > 0, "Zero ETH");

        _deposit(msg.sender, msg.value);
    }

    function burn(uint256 amount) external nonReentrant {
        require(amount > 0, "Zero amount");
        require(balanceOf(msg.sender) >= amount, "Insufficient WETH");

        _burn(msg.sender, amount);
        _reserves[msg.sender] -= amount;

        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "ETH transfer failed");
    }

    function reservesOf(address user) external view returns (uint256) {
        return _reserves[user];
    }

    receive() external payable {
        require(msg.value > 0, "Zero ETH");
        _deposit(msg.sender, msg.value);
    }
}
