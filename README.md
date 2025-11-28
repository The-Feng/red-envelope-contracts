# Red Envelope Contracts

链上抢红包系统 - 智能合约项目

## 安装

```bash
npm install
```

## 编译

```bash
npm run compile
```

## 测试

```bash
npm test
```

## 部署

### 本地网络
```bash
npm run deploy:local
```

### Sepolia 测试网
```bash
npm run deploy:sepolia
```

### Goerli 测试网
```bash
npm run deploy:goerli
```

## 环境变量

创建 `.env` 文件：

```env
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_KEY
GOERLI_RPC_URL=https://goerli.infura.io/v3/YOUR_INFURA_KEY
PRIVATE_KEY=your_private_key_here
ETHERSCAN_API_KEY=your_etherscan_api_key_here
```

## 合约说明

### RedEnvelope.sol

主要的红包合约，包含以下功能：

- `createEnvelope(uint256 _totalCount)`: 创建红包
- `claimEnvelope(uint256 _envelopeId)`: 抢红包
- `getEnvelopeInfo(uint256 _envelopeId)`: 获取红包信息
- `hasClaimed(uint256 _envelopeId, address _address)`: 检查是否已抢过
- `getParticipants(uint256 _envelopeId)`: 获取参与者列表

