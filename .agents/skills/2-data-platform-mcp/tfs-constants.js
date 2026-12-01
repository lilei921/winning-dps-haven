/**
 * TFS MCP Server - 常量定义
 *
 * 集合、项目映射等静态数据
 */

const TFS_SERVER_URL = 'http://tfs2018-web.winning.com.cn:8080/tfs';
const TFS_PROVIDER_ID = 'tfs-pat';

// 集合定义
const COLLECTIONS = {
  DefaultCollection: {
    name: 'DefaultCollection',
    url: `${TFS_SERVER_URL}/DefaultCollection`,
    description: '默认集合',
  },
  PubTech: {
    name: 'PubTech',
    url: `${TFS_SERVER_URL}/PubTech`,
    description: '公共技术集合',
  },
  QuickShare: {
    name: 'QuickShare',
    url: `${TFS_SERVER_URL}/QuickShare`,
    description: '快速共享集合',
  },
  'WINNING-6.0': {
    name: 'WINNING-6.0',
    url: `${TFS_SERVER_URL}/WINNING-6.0`,
    description: '主集合',
  },
  WinCode: {
    name: 'WinCode',
    url: `${TFS_SERVER_URL}/WinCode`,
    description: 'WinCode 项目集合',
  },
  WN_AILab: {
    name: 'WN_AILab',
    url: `${TFS_SERVER_URL}/WN_AILab`,
    description: 'AI 实验室集合',
  },
  WN_CQ: {
    name: 'WN_CQ',
    url: `${TFS_SERVER_URL}/WN_CQ`,
    description: '重庆集合',
  },
  WN_DataHis: {
    name: 'WN_DataHis',
    url: `${TFS_SERVER_URL}/WN_DataHis`,
    description: '数据历史集合',
  },
  WN_Data_Platform: {
    name: 'WN_Data_Platform',
    url: `${TFS_SERVER_URL}/WN_Data_Platform`,
    description: '数据平台集合',
  },
  WN_Design: {
    name: 'WN_Design',
    url: `${TFS_SERVER_URL}/WN_Design`,
    description: '设计集合',
  },
  WN_DrugsKB: {
    name: 'WN_DrugsKB',
    url: `${TFS_SERVER_URL}/WN_DrugsKB`,
    description: '药品知识库集合',
  },
  WN_HIS: {
    name: 'WN_HIS',
    url: `${TFS_SERVER_URL}/WN_HIS`,
    description: 'HIS产品集合',
  },
  WN_HLW: {
    name: 'WN_HLW',
    url: `${TFS_SERVER_URL}/WN_HLW`,
    description: '互联网医疗集合',
  },
  WN_HS: {
    name: 'WN_HS',
    url: `${TFS_SERVER_URL}/WN_HS`,
    description: 'HS集合',
  },
  WN_IT: {
    name: 'WN_IT',
    url: `${TFS_SERVER_URL}/WN_IT`,
    description: 'IT集合',
  },
  WN_Internet: {
    name: 'WN_Internet',
    url: `${TFS_SERVER_URL}/WN_Internet`,
    description: '互联网集合',
  },
  'WN_PH-Platform': {
    name: 'WN_PH-Platform',
    url: `${TFS_SERVER_URL}/WN_PH-Platform`,
    description: '公共卫生平台集合',
  },
  WN_PlanningCenter: {
    name: 'WN_PlanningCenter',
    url: `${TFS_SERVER_URL}/WN_PlanningCenter`,
    description: '规划中心集合',
  },
  WN_Project: {
    name: 'WN_Project',
    url: `${TFS_SERVER_URL}/WN_Project`,
    description: '项目管理集合',
  },
  WN_SX: {
    name: 'WN_SX',
    url: `${TFS_SERVER_URL}/WN_SX`,
    description: 'SX 业务集合',
  },
  WN_TECH: {
    name: 'WN_TECH',
    url: `${TFS_SERVER_URL}/WN_TECH`,
    description: '技术平台集合',
  },
  WN_TJ: {
    name: 'WN_TJ',
    url: `${TFS_SERVER_URL}/WN_TJ`,
    description: '天津集合',
  },
  WN_ToolDept: {
    name: 'WN_ToolDept',
    url: `${TFS_SERVER_URL}/WN_ToolDept`,
    description: '工具部门集合',
  },
  WN_ZT: {
    name: 'WN_ZT',
    url: `${TFS_SERVER_URL}/WN_ZT`,
    description: '中台集合',
  },
};

// 项目到集合的映射
const PROJECT_TO_COLLECTION = {
  'WiNEX-Copilot': 'WINNING-6.0',
  'WiNEX-Outpatient': 'WINNING-6.0',
  'WiNEX-Inpatient': 'WINNING-6.0',
  'WiNEX-Emergency': 'WINNING-6.0',
  'WiNEX-General': 'WINNING-6.0',
  'WiNEX-MiddlePlatform': 'WINNING-6.0',
  'WiNEX-Cloud': 'WINNING-6.0',
  'WiNEX-Integration': 'WINNING-6.0',
  'WiNEX-PublicHealth': 'WN_PH-Platform',
  Framework: 'WN_HIS',
  CIS: 'WN_HIS',
  NIS: 'WN_HIS',
  EMNIS: 'WN_HIS',
  LIS60: 'WN_TECH',
  PACS_Viewer: 'WN_TECH',
  HSP: 'WN_TJ',
  TJHIS: 'WN_TJ',
  'EMR-CLOUD': 'WN_TJ',
  CMS: 'WN_TJ',
  OA: 'WN_TJ',
  HRMIS: 'WN_TJ',
  'CIS-CLOUD': 'WN_TJ',
  PEIS: 'WN_TJ',
  'API-OTHERS': 'WN_TJ',
  'API-WINNING': 'WN_TJ',
};

// 项目列表
const PROJECTS = {
  'WiNEX-Copilot': 'a3f67cbb-d375-4a58-a6c8-da448150c495',
  'WiNEX-Outpatient': 'e17bb6a1-2677-4695-8202-c3c296bbd05c',
  'WiNEX-Inpatient': '9e4a971d-4027-4c9a-b55b-f0b74487afb5',
  'WiNEX-Emergency': '5f498025-58dd-4ba0-8137-3fc962e1acaf',
  'WiNEX-General': '250f7599-5c8c-4e93-892c-71157224ae73',
  'WiNEX-MiddlePlatform': '8ef8a81d-59bd-455e-a86c-2687ba9b6e03',
  'WiNEX-Cloud': 'd4361d76-6ff9-4fc3-851c-536d9305c40c',
  'WiNEX-Integration': '7c4d1061-6885-4c24-8096-1e1fc9795432',
  'WiNEX-PublicHealth': 'd5a8550c-3ced-4742-83ae-9dd4c7a548aa',
  Framework: '76afaec7-fac6-404e-a758-1de96e5c7f72',
  CIS: '6330259e-25fe-40a8-949f-e75043742644',
  NIS: '77acde39-5acb-473d-8cfb-96c6ee4a555d',
  EMNIS: 'a74fe9b7-8a17-4d22-8b4e-d6d998823e2a',
  LIS60: '95ce4d88-d5cf-43dd-8c19-cfe57e51cc10',
  PACS_Viewer: '6cc17d90-ab03-4223-82f3-17563f858bff',
  HSP: 'bb28f15d-b9b7-4dbf-b9e1-8a40f049a5e7',
  TJHIS: '68a2601e-2c44-4fea-832e-cf2d1ff20e39',
  'EMR-CLOUD': 'cbbd93ab-9b4d-4fd3-8d8e-fb9228441b03',
  CMS: '2c738a05-df11-4b3b-9f44-47d878181319',
  OA: '0bf92cec-e364-4585-93b5-5eeb12437d3f',
  HRMIS: 'd24c2e9d-f75b-4573-a8a1-cc2246fcaeb0',
  'CIS-CLOUD': '847250f9-15bf-43eb-9fe0-7c58f12445ed',
  PEIS: '28892122-8875-405a-bd44-bac7c6aab06d',
  'API-OTHERS': 'd03ff304-9b53-4b5f-9160-0786dbba34e9',
  'API-WINNING': '5a58f19e-93fc-432c-ae1d-87be90cc51a3',
};

module.exports = {
  TFS_SERVER_URL,
  TFS_PROVIDER_ID,
  COLLECTIONS,
  PROJECT_TO_COLLECTION,
  PROJECTS,
};
