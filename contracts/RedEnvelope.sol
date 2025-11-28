// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title RedEnvelope
 * @dev 链上抢红包系统合约
 */
contract RedEnvelope {
    // 红包结构
    struct Envelope {
        address creator;           // 发红包的人
        uint256 totalAmount;        // 红包总金额
        uint256 remainingAmount;    // 剩余金额
        uint256 totalCount;         // 红包总个数
        uint256 remainingCount;    // 剩余个数
        uint256 createTime;         // 创建时间
        bool isActive;              // 是否有效
        mapping(address => bool) claimed; // 记录每个地址是否已抢过
        address[] participants;     // 参与者列表
    }

    // 红包ID到红包信息的映射
    mapping(uint256 => Envelope) public envelopes;
    
    // 红包ID计数器
    uint256 public envelopeCounter;
    
    // 事件定义
    event EnvelopeCreated(
        uint256 indexed envelopeId,
        address indexed creator,
        uint256 totalAmount,
        uint256 totalCount,
        uint256 createTime
    );
    
    event EnvelopeClaimed(
        uint256 indexed envelopeId,
        address indexed claimer,
        uint256 amount,
        uint256 remainingAmount,
        uint256 remainingCount
    );
    
    event EnvelopeFinished(
        uint256 indexed envelopeId,
        address indexed creator
    );
    
    event AlreadyClaimed(
        uint256 indexed envelopeId,
        address indexed claimer
    );
    
    event EnvelopeEmpty(
        uint256 indexed envelopeId
    );

    /**
     * @dev 创建红包
     * @param _totalCount 红包总个数
     */
    function createEnvelope(uint256 _totalCount) external payable {
        require(msg.value > 0, "Amount must be greater than 0");
        require(_totalCount > 0, "Count must be greater than 0");
        require(msg.value >= _totalCount, "Amount must be at least equal to count");
        
        uint256 envelopeId = envelopeCounter++;
        
        Envelope storage envelope = envelopes[envelopeId];
        envelope.creator = msg.sender;
        envelope.totalAmount = msg.value;
        envelope.remainingAmount = msg.value;
        envelope.totalCount = _totalCount;
        envelope.remainingCount = _totalCount;
        envelope.createTime = block.timestamp;
        envelope.isActive = true;
        
        emit EnvelopeCreated(
            envelopeId,
            msg.sender,
            msg.value,
            _totalCount,
            block.timestamp
        );
    }

    /**
     * @dev 抢红包
     * @param _envelopeId 红包ID
     */
    function claimEnvelope(uint256 _envelopeId) external {
        Envelope storage envelope = envelopes[_envelopeId];
        
        require(envelope.isActive, "Envelope is not active");
        require(envelope.remainingCount > 0, "Envelope is empty");
        require(!envelope.claimed[msg.sender], "You have already claimed");
        
        // 检查是否已经抢过
        if (envelope.claimed[msg.sender]) {
            emit AlreadyClaimed(_envelopeId, msg.sender);
            return;
        }
        
        // 计算本次抢到的金额
        uint256 amount;
        if (envelope.remainingCount == 1) {
            // 最后一个红包，拿走剩余所有金额
            amount = envelope.remainingAmount;
        } else {
            // 随机算法：使用区块难度和时间戳生成伪随机数
            uint256 random = uint256(keccak256(abi.encodePacked(
                block.prevrandao,
                block.timestamp,
                msg.sender,
                envelope.remainingAmount,
                envelope.remainingCount
            )));
            
            // 确保金额在合理范围内（至少1 wei，最多不超过剩余金额的90%）
            uint256 maxAmount = envelope.remainingAmount * 90 / 100;
            if (maxAmount == 0) {
                maxAmount = 1;
            }
            amount = (random % maxAmount) + 1;
            
            // 确保不会超过剩余金额
            if (amount > envelope.remainingAmount) {
                amount = envelope.remainingAmount;
            }
        }
        
        // 更新状态
        envelope.remainingAmount -= amount;
        envelope.remainingCount -= 1;
        envelope.claimed[msg.sender] = true;
        envelope.participants.push(msg.sender);
        
        // 转账给抢红包的人
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");
        
        emit EnvelopeClaimed(
            _envelopeId,
            msg.sender,
            amount,
            envelope.remainingAmount,
            envelope.remainingCount
        );
        
        // 如果红包抢完了，触发完成事件
        if (envelope.remainingCount == 0) {
            envelope.isActive = false;
            emit EnvelopeFinished(_envelopeId, envelope.creator);
        }
    }

    /**
     * @dev 获取红包信息
     * @param _envelopeId 红包ID
     */
    function getEnvelopeInfo(uint256 _envelopeId) external view returns (
        address creator,
        uint256 totalAmount,
        uint256 remainingAmount,
        uint256 totalCount,
        uint256 remainingCount,
        uint256 createTime,
        bool isActive
    ) {
        Envelope storage envelope = envelopes[_envelopeId];
        return (
            envelope.creator,
            envelope.totalAmount,
            envelope.remainingAmount,
            envelope.totalCount,
            envelope.remainingCount,
            envelope.createTime,
            envelope.isActive
        );
    }

    /**
     * @dev 检查地址是否已抢过红包
     * @param _envelopeId 红包ID
     * @param _address 要检查的地址
     */
    function hasClaimed(uint256 _envelopeId, address _address) external view returns (bool) {
        return envelopes[_envelopeId].claimed[_address];
    }

    /**
     * @dev 获取参与者列表
     * @param _envelopeId 红包ID
     */
    function getParticipants(uint256 _envelopeId) external view returns (address[] memory) {
        return envelopes[_envelopeId].participants;
    }
}

