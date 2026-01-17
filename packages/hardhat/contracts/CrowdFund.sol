// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract CrowdFund {
    // ======== 错误定义 ========
    error DeadlineReached();
    error DeadlineNotReached();
    error GoalNotReached();
    error GoalAlreadyReached();
    error NoContribution();
    error FundingComplete();
    error TransferFailed();
    error NotOpenToWithdraw();
    error WithdrawTransferFailed(address to, uint256 amount);
    error TooEarly(uint256 deadline, uint256 currentTimestamp);
    error AlreadyCompleted();
    
    // ======== 修饰符 ========
    modifier notCompleted() {
        if (funded) {
            revert AlreadyCompleted();
        }
        _;
    }
    
    // ======== 事件定义 ========
    event Contribute(address indexed contributor, uint256 amount);
    event Funded(uint256 amount);
    event Withdrawn(address indexed contributor, uint256 amount);
    
    // ======== 状态变量 ========
    address public immutable recipient;
    uint256 public constant threshold = 1 ether;
    uint256 public deadline;
    bool public openToWithdraw = false;
    uint256 public totalCollected;
    bool public funded;
    
    mapping(address => uint256) public balances;
    
    // ======== 构造函数 ========
    constructor() {
        recipient = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
        deadline = block.timestamp + 3 minutes;
    }
    
    // ======== 公共函数 ========
    
    function contribute() external payable notCompleted {
        if (msg.value == 0) {
            revert("Contribution must be greater than 0");
        }
        
        if (block.timestamp > deadline) {
            revert DeadlineReached();
        }
        
        balances[msg.sender] += msg.value;
        totalCollected += msg.value;
        
        emit Contribute(msg.sender, msg.value);
    }
    
    function complete() external notCompleted {
        if (block.timestamp < deadline) {
            revert DeadlineNotReached();
        }
        
        if (totalCollected < threshold) {
            openToWithdraw = true;
            revert GoalNotReached();
        }
        
        funded = true;
        openToWithdraw = false;
        
        uint256 contractBalance = address(this).balance;
        (bool success, ) = recipient.call{value: contractBalance}("");
        if (!success) {
            revert TransferFailed();
        }
        
        emit Funded(contractBalance);
    }
    
    function withdraw() external notCompleted {
        if (block.timestamp < deadline) {
            revert DeadlineNotReached();
        }
        
        if (!openToWithdraw) {
            revert NotOpenToWithdraw();
        }
        
        uint256 amount = balances[msg.sender];
        if (amount == 0) {
            revert NoContribution();
        }
        
        balances[msg.sender] = 0;
        
        (bool success, ) = msg.sender.call{value: amount}("");
        if (!success) {
            revert WithdrawTransferFailed(msg.sender, amount);
        }
        
        emit Withdrawn(msg.sender, amount);
    }
    
    function execute() external notCompleted {
        if (block.timestamp < deadline) {
            revert TooEarly(deadline, block.timestamp);
        }
        
        if (funded || openToWithdraw) {
            revert("Already executed");
        }
        
        if (totalCollected >= threshold) {
            funded = true;
            openToWithdraw = false;
            
            uint256 contractBalance = address(this).balance;
            (bool success, ) = recipient.call{value: contractBalance}("");
            require(success, "Transfer failed");
            
            emit Funded(contractBalance);
        } else {
            openToWithdraw = true;
        }
    }
    
    // ======== receive() 函数 ========
    receive() external payable {
        // 直接处理捐款逻辑
        if (msg.value == 0) return;
        if (block.timestamp > deadline) return;
        if (funded) return;
        
        balances[msg.sender] += msg.value;
        totalCollected += msg.value;
        emit Contribute(msg.sender, msg.value);
    }
    
    // ======== 视图函数 ========
    
    function balance() external view returns (uint256) {
        return address(this).balance;
    }
    
    function isGoalReached() external view returns (bool) {
        return totalCollected >= threshold;
    }
    
    function isDeadlineReached() external view returns (bool) {
        return block.timestamp >= deadline;
    }
    
    function timeLeft() external view returns (uint256) {
        if (block.timestamp >= deadline) {
            return 0;
        }
        return deadline - block.timestamp;
    }
}