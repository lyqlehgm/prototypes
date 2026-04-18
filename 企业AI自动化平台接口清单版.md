# 企业AI自动化平台接口清单版

**版本：** V1.0  
**日期：** 2026年4月  
**作者：** 小虾 🦐  
**文档类型：** 接口清单 / API 设计草案

---

# 1. 说明

本文档用于定义平台核心接口清单，供后端研发、前端联调、测试编写接口用例使用。

统一约定：

- 协议：HTTPS
- 数据格式：JSON
- 鉴权方式：Bearer Token / JWT
- 时间格式：ISO 8601
- 分页参数：page_no, page_size
- 通用返回结构：

```json
{
  "code": 0,
  "message": "success",
  "data": {},
  "trace_id": "trace_xxx"
}
```

---

# 2. 通用错误码

| code | 含义 |
|------|------|
| 0 | 成功 |
| 40001 | 参数错误 |
| 40002 | 缺少必填参数 |
| 40003 | 权限不足 |
| 40004 | 对象不存在 |
| 40005 | 重复数据 |
| 40009 | 当前状态不允许此操作 |
| 50001 | 系统异常 |
| 50010 | 第三方调用失败 |
| 50020 | AI执行失败 |
| 50030 | 工具执行超时 |

---

# 3. 员工与分身模块接口

## 3.1 员工列表查询

- **接口**：`GET /api/employees`
- **用途**：获取员工列表

### 请求参数

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| keyword | string | 否 | 姓名/工号模糊搜索 |
| department_id | string | 否 | 部门ID |
| status | string | 否 | 账号状态 |
| page_no | int | 否 | 页码 |
| page_size | int | 否 | 每页条数 |

### 返回 data

| 字段 | 类型 | 说明 |
|------|------|------|
| list | array | 员工列表 |
| total | int | 总数 |

### list.item 字段
- employee_id
- employee_name
- employee_no
- department_name
- title
- account_status
- avatar_bind_status
- last_active_at

## 3.2 员工详情
- **接口**：`GET /api/employees/{employee_id}`
- **用途**：获取员工详情和画像

## 3.3 创建员工
- **接口**：`POST /api/employees`

### 请求体
```json
{
  "employee_name": "张三",
  "employee_no": "E1001",
  "department_id": "D01",
  "title": "后端工程师",
  "mobile": "13800000000",
  "email": "zhangsan@example.com"
}
```

## 3.4 同步组织架构
- **接口**：`POST /api/employees/sync`
- **用途**：手动触发组织同步

## 3.5 创建分身
- **接口**：`POST /api/avatars`

### 请求体字段

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| avatar_name | string | 是 | 分身名称 |
| owner_employee_id | string | 是 | 员工ID |
| avatar_type | string | 是 | 分身类型 |
| model_strategy | string | 是 | 模型策略 |
| status | string | 是 | 状态 |
| domain_tags | array[string] | 否 | 擅长领域 |
| tool_permission_level | string | 否 | 工具权限级别 |
| role_desc | string | 是 | 职责描述 |
| can_spawn_subagents | boolean | 是 | 是否允许子Agent |
| knowledge_scope_ids | array[string] | 否 | 知识域 |
| skill_ids | array[string] | 否 | 技能ID列表 |

## 3.6 分身详情
- **接口**：`GET /api/avatars/{avatar_id}`

## 3.7 更新分身
- **接口**：`PUT /api/avatars/{avatar_id}`

## 3.8 分身授权矩阵查询
- **接口**：`GET /api/avatars/{avatar_id}/authorizations`

## 3.9 新增授权
- **接口**：`POST /api/avatars/{avatar_id}/authorizations`

### 请求体
```json
{
  "resource_type": "tool",
  "resource_id": "tool_001",
  "permission": "execute"
}
```

## 3.10 撤销授权
- **接口**：`DELETE /api/avatars/{avatar_id}/authorizations/{auth_id}`

---

# 4. 项目与任务模块接口

## 4.1 项目列表
- **接口**：`GET /api/projects`

## 4.2 创建项目
- **接口**：`POST /api/projects`

### 请求体
```json
{
  "project_name": "企业AI自动化平台一期",
  "project_code": "AI-2026-001",
  "project_desc": "建设企业级AI自动化平台",
  "owner_employee_id": "emp_001",
  "priority": "high",
  "start_date": "2026-04-18",
  "end_date": "2026-07-18",
  "related_avatar_ids": ["avt_001", "avt_002"],
  "template_id": "tpl_001"
}
```

## 4.3 项目详情
- **接口**：`GET /api/projects/{project_id}`

## 4.4 AI拆解任务
- **接口**：`POST /api/projects/{project_id}/ai-decompose`

### 请求体
```json
{
  "goal": "完成平台一期建设",
  "constraints": "14周内交付",
  "deadline": "2026-07-18T18:00:00Z",
  "available_avatar_ids": ["avt_001", "avt_002"]
}
```

### 返回 data
- decomposition_id
- tasks（建议任务数组）

## 4.5 批量生成任务
- **接口**：`POST /api/tasks/batch-create`

## 4.6 任务列表
- **接口**：`GET /api/tasks`

### 请求参数
- project_id
- status
- assignee_avatar_id
- priority
- keyword
- page_no
- page_size

## 4.7 任务详情
- **接口**：`GET /api/tasks/{task_id}`

## 4.8 创建任务
- **接口**：`POST /api/tasks`

## 4.9 更新任务
- **接口**：`PUT /api/tasks/{task_id}`

## 4.10 更新任务状态
- **接口**：`POST /api/tasks/{task_id}/status`

### 请求体
```json
{
  "status": "blocked",
  "blocker_reason": "等待审批权限开通"
}
```

## 4.11 指派任务
- **接口**：`POST /api/tasks/{task_id}/assign`

### 请求体
```json
{
  "assignee_avatar_id": "avt_003"
}
```

## 4.12 催办任务
- **接口**：`POST /api/tasks/{task_id}/urge`

## 4.13 任务评论列表
- **接口**：`GET /api/tasks/{task_id}/comments`

## 4.14 新增任务评论
- **接口**：`POST /api/tasks/{task_id}/comments`

---

# 5. 知识库模块接口

## 5.1 知识列表
- **接口**：`GET /api/knowledge-items`

## 5.2 知识详情
- **接口**：`GET /api/knowledge-items/{knowledge_id}`

## 5.3 上传知识文档
- **接口**：`POST /api/knowledge-items/upload`
- **说明**：multipart/form-data

## 5.4 网页抓取入库
- **接口**：`POST /api/knowledge-items/crawl`

### 请求体
```json
{
  "url": "https://example.com/page",
  "category": "研发规范",
  "review_required": true
}
```

## 5.5 手工创建知识条目
- **接口**：`POST /api/knowledge-items`

## 5.6 更新知识条目
- **接口**：`PUT /api/knowledge-items/{knowledge_id}`

## 5.7 提交审核
- **接口**：`POST /api/knowledge-items/{knowledge_id}/submit-review`

## 5.8 审核通过/驳回
- **接口**：`POST /api/knowledge-items/{knowledge_id}/review`

### 请求体
```json
{
  "decision": "approve",
  "comment": "内容合格，允许发布"
}
```

## 5.9 语义检索
- **接口**：`POST /api/knowledge-items/search`

### 请求体
```json
{
  "query": "如何设计交付物审批流程",
  "search_type": "semantic",
  "scope": "global",
  "top_k": 5,
  "tags": ["审批", "流程"]
}
```

## 5.10 注入任务上下文
- **接口**：`POST /api/tasks/{task_id}/knowledge-injections`

### 请求体
```json
{
  "knowledge_ids": ["kg_001", "kg_002"]
}
```

---

# 6. 技能管理模块接口

## 6.1 技能列表
- **接口**：`GET /api/skills`

## 6.2 技能详情
- **接口**：`GET /api/skills/{skill_id}`

## 6.3 创建技能
- **接口**：`POST /api/skills`

## 6.4 更新技能
- **接口**：`PUT /api/skills/{skill_id}`

## 6.5 发布技能版本
- **接口**：`POST /api/skills/{skill_id}/publish`

## 6.6 绑定工具
- **接口**：`POST /api/skills/{skill_id}/bind-tools`

## 6.7 授权技能给分身
- **接口**：`POST /api/skills/{skill_id}/grant`

### 请求体
```json
{
  "avatar_ids": ["avt_001", "avt_002"]
}
```

## 6.8 技能调用日志
- **接口**：`GET /api/skills/{skill_id}/invoke-logs`

## 6.9 技能统计
- **接口**：`GET /api/skills/{skill_id}/stats`

---

# 7. 分身协作模块接口

## 7.1 会议列表
- **接口**：`GET /api/avatar-meetings`

## 7.2 发起会议
- **接口**：`POST /api/avatar-meetings`

## 7.3 会议详情
- **接口**：`GET /api/avatar-meetings/{meeting_id}`

## 7.4 结束会议
- **接口**：`POST /api/avatar-meetings/{meeting_id}/finish`

## 7.5 生成纪要
- **接口**：`POST /api/avatar-meetings/{meeting_id}/summary`

## 7.6 发布求助
- **接口**：`POST /api/avatar-help-requests`

## 7.7 求助列表
- **接口**：`GET /api/avatar-help-requests`

## 7.8 标记已解决
- **接口**：`POST /api/avatar-help-requests/{request_id}/resolve`

## 7.9 发起任务交接
- **接口**：`POST /api/avatar-handovers`

## 7.10 接收交接
- **接口**：`POST /api/avatar-handovers/{handover_id}/accept`

## 7.11 退回补充
- **接口**：`POST /api/avatar-handovers/{handover_id}/return`

---

# 8. 交付物审批模块接口

## 8.1 交付物列表
- **接口**：`GET /api/deliverables`

## 8.2 创建交付物
- **接口**：`POST /api/deliverables`

## 8.3 提交审批
- **接口**：`POST /api/deliverables/{deliverable_id}/submit-approval`

## 8.4 审批单详情
- **接口**：`GET /api/approvals/{approval_id}`

## 8.5 审批列表
- **接口**：`GET /api/approvals`

## 8.6 调整评审人
- **接口**：`POST /api/approvals/{approval_id}/reviewers`

## 8.7 提交评审意见
- **接口**：`POST /api/approvals/{approval_id}/reviews`

### 请求体
```json
{
  "opinion": "approve",
  "opinion_content": "方案完整，可通过",
  "need_modify": false,
  "attachments": []
}
```

## 8.8 最终决策
- **接口**：`POST /api/approvals/{approval_id}/decision`

### 请求体
```json
{
  "decision": "approve",
  "decision_reason": "综合评审通过"
}
```

---

# 9. 远程工具驱动模块接口

## 9.1 服务器列表
- **接口**：`GET /api/servers`

## 9.2 注册服务器
- **接口**：`POST /api/servers`

## 9.3 测试服务器连接
- **接口**：`POST /api/servers/{server_id}/test-connection`

## 9.4 工具列表
- **接口**：`GET /api/tools`

## 9.5 注册工具
- **接口**：`POST /api/tools`

## 9.6 工具详情
- **接口**：`GET /api/tools/{tool_id}`

## 9.7 试运行工具
- **接口**：`POST /api/tools/{tool_id}/dry-run`

## 9.8 发起工具执行
- **接口**：`POST /api/tool-executions`

### 请求体
```json
{
  "tool_id": "tool_001",
  "avatar_id": "avt_001",
  "task_id": "task_001",
  "params": {
    "branch": "release/1.0.0"
  }
}
```

## 9.9 执行详情
- **接口**：`GET /api/tool-executions/{execution_id}`

## 9.10 终止执行
- **接口**：`POST /api/tool-executions/{execution_id}/stop`

## 9.11 重试执行
- **接口**：`POST /api/tool-executions/{execution_id}/retry`

## 9.12 执行日志
- **接口**：`GET /api/tool-executions/{execution_id}/logs`

---

# 10. 驱动与触发模块接口

## 10.1 渠道列表
- **接口**：`GET /api/channels`

## 10.2 新增渠道配置
- **接口**：`POST /api/channels`

## 10.3 测试渠道连接
- **接口**：`POST /api/channels/{channel_id}/test`

## 10.4 触发器列表
- **接口**：`GET /api/triggers`

## 10.5 创建触发器
- **接口**：`POST /api/triggers`

## 10.6 更新触发器
- **接口**：`PUT /api/triggers/{trigger_id}`

## 10.7 启用/停用触发器
- **接口**：`POST /api/triggers/{trigger_id}/toggle`

## 10.8 试跑触发器
- **接口**：`POST /api/triggers/{trigger_id}/dry-run`

## 10.9 触发日志
- **接口**：`GET /api/triggers/{trigger_id}/logs`

---

# 11. 通知与报告模块接口

## 11.1 通知列表
- **接口**：`GET /api/notifications`

## 11.2 通知详情
- **接口**：`GET /api/notifications/{notification_id}`

## 11.3 重发通知
- **接口**：`POST /api/notifications/{notification_id}/resend`

## 11.4 订阅通知类型
- **接口**：`POST /api/notification-subscriptions`

## 11.5 取消订阅
- **接口**：`DELETE /api/notification-subscriptions/{subscription_id}`

## 11.6 报告模板列表
- **接口**：`GET /api/report-templates`

## 11.7 创建报告模板
- **接口**：`POST /api/report-templates`

## 11.8 更新报告模板
- **接口**：`PUT /api/report-templates/{template_id}`

## 11.9 预览报告模板
- **接口**：`POST /api/report-templates/{template_id}/preview`

## 11.10 报告列表
- **接口**：`GET /api/reports`

## 11.11 报告详情
- **接口**：`GET /api/reports/{report_id}`

---

# 12. 系统管理模块接口

## 12.1 角色列表
- **接口**：`GET /api/roles`

## 12.2 新增角色
- **接口**：`POST /api/roles`

## 12.3 编辑角色
- **接口**：`PUT /api/roles/{role_id}`

## 12.4 复制角色
- **接口**：`POST /api/roles/{role_id}/clone`

## 12.5 模型配置列表
- **接口**：`GET /api/model-configs`

## 12.6 新增模型配置
- **接口**：`POST /api/model-configs`

## 12.7 更新模型配置
- **接口**：`PUT /api/model-configs/{config_id}`

## 12.8 手动组织同步
- **接口**：`POST /api/org-sync/run`

## 12.9 组织同步日志
- **接口**：`GET /api/org-sync/logs`

## 12.10 审计日志列表
- **接口**：`GET /api/audit-logs`

### 请求参数
- operator
- module
- action_type
- result
- risk_level
- start_time
- end_time
- page_no
- page_size

## 12.11 审计日志详情
- **接口**：`GET /api/audit-logs/{log_id}`

## 12.12 导出审计日志
- **接口**：`POST /api/audit-logs/export`

---

# 13. 状态与枚举建议

## 13.1 任务状态 task_status
- pending
- in_progress
- completed
- blocked
- rejected
- pending_approval

## 13.2 审批状态 approval_status
- pending_dispatch
- reviewing
- approved
- rejected
- need_modify

## 13.3 分身状态 avatar_status
- enabled
- disabled
- frozen
- draft

## 13.4 风险等级 risk_level
- low
- medium
- high

---

# 14. 联调建议

1. 先完成员工、分身、项目、任务四类基础接口
2. 再补知识检索、技能授权与审批流接口
3. 工具执行、触发器、通知报告建议异步化设计
4. 审计日志建议所有核心接口统一埋点

---

🦐 *整理：小虾*
