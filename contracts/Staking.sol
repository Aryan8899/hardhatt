// SPDX-License-Identifier: MIT

pragma solidity 0.8.30;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract Staking is Ownable,ReentrancyGuard,Pausable {
    using SafeERC20 for IERC20;

    address public controller;

    struct UserInfo {
        uint256 amount;                // Total tokens staked
        uint256 rewardStored;         // Stored reward (from previous deposit time)
        uint256 rewardClaimed;         // Total claim reward Amount
        uint256 lastUpdateTime;        // Last time reward was calculated
        uint256 lastClaimTime;         // Last time user claimed their stake amount
        uint256 amountclaimed;
    }

    IERC20 public stakingToken;

    uint256 public totalStakeAmount;
    uint256 public totalStakeClaimAmount;
    uint256 public totalRewardClaim;

    uint256 public apy = 1000;               // in basis points (e.g., 1000 = 10%)

    uint256 public minStakeAmount;
    uint256 public stakeClaimTime = 356 days;
    uint256 public totalUniqueAddress;
    
    mapping(address => UserInfo) public userInfo;

    event Deposit(address indexed user, uint256 amount);
    event Claim(address indexed user, uint256 claimed);
    event EmergencyWithdraw(address indexed user, uint256 amount);
    event APYUpdated(uint256 newAPY);
    event Withdraw(address indexed user, uint256 staked);
    event ClaimStartTimeUpdated(uint256 timestamp);

    event TokensTransferred(address indexed token, address indexed to, uint256 amount);


    constructor(IERC20 _stakingToken, uint256 _minStakeInWei, address _initialOwner){
        require(address(_stakingToken) != address(0), "Invalid staking token");
        require(_minStakeInWei > 0 , "Should be greater than zero");
        stakingToken = _stakingToken;
        minStakeAmount = _minStakeInWei;
        _transferOwnership(_initialOwner);

    }

    modifier onlyController() {
        require(msg.sender == controller, "Not controller");
        _;
    }

    // ----------------- Admin Functions -----------------

    function setController(address _controller) external onlyOwner {
        require(_controller != address(0), "Zero address");
        controller = _controller;
    }

    function setPaused(bool _setPaused) public onlyOwner {
        return (_setPaused) ? _pause() : _unpause();
    }

    function setAPY(uint256 _apy) public onlyOwner {
        require(_apy <= 10000, "Max 100%");
        apy = _apy;
        emit APYUpdated(_apy);
    }

    function setStakeClaimTime(uint256 _timestamp) public onlyOwner {
        stakeClaimTime = _timestamp * 1 days;
        emit ClaimStartTimeUpdated(_timestamp);
    }

    function setMinStakeAmount(uint256 _minStakeInWei) public onlyOwner {
        minStakeAmount = _minStakeInWei;
    }

    function emergencyWithdraw(uint256 amount) external onlyOwner nonReentrant  {
        uint256 contractBalance = stakingToken.balanceOf(address(this));
        require(amount <= contractBalance, "Insufficient contract balance");
        stakingToken.safeTransfer(msg.sender, amount);
    }

    // ----------------- Staking Logic -----------------

    function stake( uint256 _amount) external nonReentrant whenNotPaused {
        require(_amount > 0 && _amount >= minStakeAmount, "Below min stake");

        UserInfo storage user = userInfo[msg.sender];
        
        // calculate reward from last deposit until now
        if (user.amount > 0) {
            uint256 timeElapsed = block.timestamp - user.lastUpdateTime;
            uint256 reward = calculateReward(user.amount, timeElapsed);
            user.rewardStored += reward;
        }

        if(user.lastUpdateTime == 0){
           totalUniqueAddress += 1;
        } 

        stakingToken.safeTransferFrom(msg.sender, address(this), _amount);
        totalStakeAmount += _amount;

        user.amount += _amount;
        user.lastUpdateTime = block.timestamp;

        emit Deposit(msg.sender, _amount);
    }

    function claimReward() external nonReentrant  {
        UserInfo storage user = userInfo[msg.sender];
        require(user.amount > 0, "No stake");

        uint256 timeElapsed = block.timestamp - user.lastUpdateTime;
        uint256 newReward = calculateReward(user.amount, timeElapsed);
        uint256 totalReward = user.rewardStored + newReward;

        require(totalReward > 0, "No reward");
        require(stakingToken.balanceOf(address(this)) >= totalReward, "Contract Balance is Insufficient for claim Reward");
        
        user.rewardClaimed += totalReward;
        user.rewardStored = 0;
        user.lastUpdateTime = block.timestamp;

        stakingToken.safeTransfer(msg.sender, totalReward);
        totalRewardClaim += totalReward;

        emit Claim(msg.sender, totalReward);
    }

    function withdrawStake() external nonReentrant {
        require(block.timestamp >= stakeClaimTime && stakeClaimTime > 0, "Withdrawals not started");
       
        UserInfo storage user = userInfo[msg.sender];
        require(user.amount > 0, "No stake");

        // Accumulate reward
        uint256 timeElapsed = block.timestamp - user.lastUpdateTime;
        uint256 reward = calculateReward(user.amount, timeElapsed);
        user.rewardStored += reward;

        // Calculate partial stake Amount
        uint256 claimableStakeAmount = user.amount ;
        
        require(stakingToken.balanceOf(address(this)) >= claimableStakeAmount, "Contract Balance is Insufficient for WithdrawStake");

        user.amount -= claimableStakeAmount;
        user.amountclaimed += claimableStakeAmount;
        user.lastUpdateTime = block.timestamp;
        user.lastClaimTime = block.timestamp;

        // Transfer  partial staked
        stakingToken.safeTransfer(msg.sender, claimableStakeAmount);
        totalStakeClaimAmount += claimableStakeAmount;

        emit Withdraw(msg.sender, claimableStakeAmount);
    }

    function pendingReward(address _user) external view returns (uint256) {
        UserInfo memory user = userInfo[_user];

        if (user.amount == 0 ) {
            return 0;
        }

        uint256 timeElapsed = block.timestamp - user.lastUpdateTime;

        
        uint256 newReward = calculateReward(user.amount, timeElapsed);
        uint256 totalReward = user.rewardStored + newReward;

        return totalReward;
    }

    function calculateReward(uint256 _amount, uint256 _time) public view returns (uint256) {
       return (_amount * apy * _time) / (365 days * 10000);
    }

    function transferToken( address token,  address to,  uint256 amount ) external onlyController {
        require(to != address(0), "Invalid recipient");
        require(IERC20(token).balanceOf(address(this)) >= amount," Insufficient token balance in Staking Contract ");

        IERC20(token).safeTransfer(to, amount);
        emit TokensTransferred(token, to, amount);
    }

}