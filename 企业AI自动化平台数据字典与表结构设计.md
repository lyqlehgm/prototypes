# 企业AI自动化平台数据字典与表结构设计

**版本：** V1.0  
**日期：** 2026年4月  
**作者：** 小虾 🦐  
**文档类型：** 数据字典 / 逻辑表结构 / 建模建议

---

# 一、设计目标

本文档用于承接《PRD终稿版》和《接口清单版》，将业务对象进一步拆解为可落库、可建表、可联调的数据模型。

目标：

1. 明确核心实体表
2. 明确字段类型、长度、是否必填、默认值
3. 明确主键、唯一键、索引、外键关系建议
4. 明确状态字段与枚举值建议
5. 为研发建库、ORM建模、接口联调提供依据

---

# 二、建模原则

## 2.1 通用原则

- 主键统一使用 `bigint` 或 `varchar(64)` 雪花ID/业务ID，本文以 `varchar(64)` 表达
- 时间字段统一使用 `datetime`
- 状态字段统一使用 `varchar(32)` 或 `tinyint`
- 扩展属性统一预留 `ext_json` 字段
- 高频查询字段必须加索引
- 审计型表默认不做物理删除，采用逻辑删除或状态失效

## 2.2 通用字段建议

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| created_at | datetime | 创建时间 |
| created_by | varchar(64) | 创建人 |
| updated_at | datetime | 更新时间 |
| updated_by | varchar(64) | 更新人 |
| is_deleted | tinyint | 逻辑删除标记，0否1是 |
| ext_json | json | 扩展字段 |

---

# 三、核心业务表

---

# 3.1 员工表 employee

## 表说明
存储企业员工基础信息。

## 字段设计

| 字段名 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|------|------|
| id | varchar(64) | 是 | - | 主键 |
| employee_no | varchar(64) | 否 | null | 工号，建议唯一 |
| employee_name | varchar(128) | 是 | - | 员工姓名 |
| department_id | varchar(64) | 是 | - | 部门ID |
| department_name | varchar(128) | 是 | - | 部门名称 |
| title | varchar(128) | 否 | null | 岗位 |
| mobile | varchar(32) | 否 | null | 手机号 |
| email | varchar(128) | 否 | null | 邮箱 |
| source_system | varchar(32) | 是 | manual | 数据来源 |
| account_status | varchar(32) | 是 | enabled | 账号状态 |
| manager_id | varchar(64) | 否 | null | 直属上级 |
| avatar_url | varchar(512) | 否 | null | 头像地址 |
| tags_json | json | 否 | null | 标签集合 |
| created_at | datetime | 是 | CURRENT_TIMESTAMP | 创建时间 |
| created_by | varchar(64) | 否 | null | 创建人 |
| updated_at | datetime | 是 | CURRENT_TIMESTAMP | 更新时间 |
| updated_by | varchar(64) | 否 | null | 更新人 |
| is_deleted | tinyint | 是 | 0 | 逻辑删除 |
| ext_json | json | 否 | null | 扩展字段 |

## 索引建议

- PK：`id`
- UK：`employee_no`
- IDX：`department_id`
- IDX：`account_status`
- IDX：`manager_id`

## 枚举建议

### account_status
- enabled
- disabled
- frozen
- resigned

### source_system
- ad
- feishu
- dingtalk
- manual

---

# 3.2 分身表 avatar_agent

## 表说明
存储数字分身主体信息。

## 字段设计

| 字段名 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|------|------|
| id | varchar(64) | 是 | - | 主键 |
| avatar_name | varchar(128) | 是 | - | 分身名称 |
| owner_employee_id | varchar(64) | 是 | - | 所属员工ID |
| avatar_type | varchar(32) | 是 | general | 分身类型 |
| role_desc | text | 是 | - | 分身职责 |
| status | varchar(32) | 是 | enabled | 状态 |
| model_strategy | varchar(32) | 是 | standard | 模型策略 |
| prompt_profile | text | 否 | null | Prompt配置 |
| tool_permission_level | varchar(32) | 否 | low | 工具权限等级 |
| can_spawn_subagents | tinyint | 是 | 1 | 是否允许子Agent |
| risk_level | varchar(32) | 是 | low | 风险等级 |
| last_active_at | datetime | 否 | null | 最近活跃时间 |
| created_at | datetime | 是 | CURRENT_TIMESTAMP | 创建时间 |
| created_by | varchar(64) | 否 | null | 创建人 |
| updated_at | datetime | 是 | CURRENT_TIMESTAMP | 更新时间 |
| updated_by | varchar(64) | 否 | null | 更新人 |
| is_deleted | tinyint | 是 | 0 | 逻辑删除 |
| ext_json | json | 否 | null | 扩展字段 |

## 索引建议
- PK：`id`
- IDX：`owner_employee_id`
- IDX：`avatar_type`
- IDX：`status`
- IDX：`risk_level`

## 枚举建议

### avatar_type
- general
- developer
- ops
- project_manager
- document

### status
- enabled
- disabled
- frozen
- draft

### model_strategy
- standard
- reasoning
- low_cost

---

# 3.3 分身标签表 avatar_tag_rel

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| avatar_id | varchar(64) | 分身ID |
| tag_name | varchar(64) | 标签名 |

索引建议：
- IDX：`avatar_id`
- IDX：`tag_name`

---

# 3.4 分身技能关联表 avatar_skill_rel

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| avatar_id | varchar(64) | 分身ID |
| skill_id | varchar(64) | 技能ID |
| grant_status | varchar(32) | 授权状态 |
| granted_at | datetime | 授权时间 |
| granted_by | varchar(64) | 授权人 |

索引建议：
- UK：`avatar_id + skill_id`
- IDX：`grant_status`

---

# 3.5 分身资源授权表 avatar_authorization

## 表说明
存储分身对知识、技能、工具等资源的授权关系。

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| avatar_id | varchar(64) | 分身ID |
| resource_type | varchar(32) | resource类型 |
| resource_id | varchar(64) | 资源ID |
| permission_level | varchar(32) | 权限等级 |
| approval_required | tinyint | 是否需审批 |
| approval_status | varchar(32) | 审批状态 |
| effective_at | datetime | 生效时间 |
| expired_at | datetime | 失效时间 |
| created_at | datetime | 创建时间 |
| created_by | varchar(64) | 创建人 |

### resource_type 枚举
- knowledge
- skill
- tool

### permission_level 枚举
- read
- execute
- manage

### approval_status 枚举
- not_required
- pending
- approved
- rejected

---

# 3.6 项目表 project

| 字段名 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | varchar(64) | 是 | 主键 |
| project_name | varchar(256) | 是 | 项目名称 |
| project_code | varchar(128) | 否 | 项目编号 |
| project_desc | text | 否 | 项目描述 |
| owner_employee_id | varchar(64) | 是 | 项目负责人 |
| priority | varchar(32) | 是 | 优先级 |
| status | varchar(32) | 是 | 项目状态 |
| progress_percent | decimal(5,2) | 否 | 项目进度 |
| start_date | date | 否 | 开始日期 |
| end_date | date | 否 | 计划结束日期 |
| actual_end_date | date | 否 | 实际结束日期 |
| template_id | varchar(64) | 否 | 模板ID |
| tags_json | json | 否 | 标签 |
| created_at | datetime | 是 | 创建时间 |
| created_by | varchar(64) | 否 | 创建人 |
| updated_at | datetime | 是 | 更新时间 |
| updated_by | varchar(64) | 否 | 更新人 |
| is_deleted | tinyint | 是 | 逻辑删除 |
| ext_json | json | 否 | 扩展字段 |

### priority 枚举
- high
- medium
- low

### status 枚举
- not_started
- in_progress
- completed
- archived
- paused

---

# 3.7 项目分身关联表 project_avatar_rel

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| project_id | varchar(64) | 项目ID |
| avatar_id | varchar(64) | 分身ID |
| role_type | varchar(32) | 角色类型 |

索引建议：
- UK：`project_id + avatar_id`

---

# 3.8 任务表 task

## 表说明
存储任务主体。

| 字段名 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | varchar(64) | 是 | 主键 |
| project_id | varchar(64) | 否 | 项目ID |
| task_title | varchar(256) | 是 | 任务标题 |
| task_desc | text | 否 | 任务描述 |
| task_type | varchar(32) | 是 | 任务类型 |
| source_type | varchar(32) | 是 | 来源类型 |
| source_id | varchar(64) | 否 | 来源对象ID |
| assignee_avatar_id | varchar(64) | 否 | 指派分身 |
| creator_id | varchar(64) | 是 | 创建人 |
| priority | varchar(32) | 是 | 优先级 |
| status | varchar(32) | 是 | 任务状态 |
| due_at | datetime | 否 | 截止时间 |
| started_at | datetime | 否 | 开始时间 |
| completed_at | datetime | 否 | 完成时间 |
| blocker_reason | text | 否 | 阻塞原因 |
| execution_strategy | text | 否 | 执行策略 |
| approval_required | tinyint | 是 | 是否需审批 |
| created_at | datetime | 是 | 创建时间 |
| created_by | varchar(64) | 否 | 创建人 |
| updated_at | datetime | 是 | 更新时间 |
| updated_by | varchar(64) | 否 | 更新人 |
| is_deleted | tinyint | 是 | 逻辑删除 |
| ext_json | json | 否 | 扩展字段 |

### task_type 枚举
- development
- document
- analysis
- ops
- approval
- knowledge_archive
- other

### source_type 枚举
- manual
- ai_decompose
- trigger

### status 枚举
- pending
- in_progress
- completed
- blocked
- rejected
- pending_approval

## 索引建议
- IDX：`project_id`
- IDX：`assignee_avatar_id`
- IDX：`status`
- IDX：`priority`
- IDX：`due_at`

---

# 3.9 任务依赖表 task_dependency

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| task_id | varchar(64) | 当前任务 |
| dependency_task_id | varchar(64) | 依赖任务 |
| dependency_type | varchar(32) | 依赖类型 |

### dependency_type
- finish_to_start
- start_to_start

---

# 3.10 任务评论表 task_comment

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| task_id | varchar(64) | 任务ID |
| commenter_type | varchar(32) | 评论者类型 |
| commenter_id | varchar(64) | 评论者ID |
| content | text | 评论内容 |
| created_at | datetime | 创建时间 |

### commenter_type
- employee
- avatar
- system

---

# 3.11 知识条目表 knowledge_item

| 字段名 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | varchar(64) | 是 | 主键 |
| title | varchar(256) | 是 | 标题 |
| content | longtext | 是 | 正文内容 |
| summary | text | 否 | 摘要 |
| category | varchar(128) | 是 | 分类 |
| source_type | varchar(32) | 是 | 来源类型 |
| source_ref_id | varchar(64) | 否 | 来源对象 |
| tags_json | json | 否 | 标签 |
| status | varchar(32) | 是 | 状态 |
| review_status | varchar(32) | 否 | 审核状态 |
| reviewer_id | varchar(64) | 否 | 审核人 |
| vector_status | varchar(32) | 否 | 向量状态 |
| scope | varchar(32) | 是 | 范围 |
| created_by | varchar(64) | 是 | 创建人 |
| created_at | datetime | 是 | 创建时间 |
| updated_at | datetime | 是 | 更新时间 |
| is_deleted | tinyint | 是 | 逻辑删除 |
| ext_json | json | 否 | 扩展字段 |

### status
- draft
- pending_review
- published
- offline

### review_status
- pending
- approved
- rejected

### vector_status
- pending
- success
- failed

### scope
- global
- department
- project
- personal

---

# 3.12 技能表 skill

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| skill_name | varchar(128) | 技能名称 |
| skill_type | varchar(32) | 技能类型 |
| description | text | 描述 |
| input_schema | json | 输入定义 |
| output_schema | json | 输出定义 |
| default_model | varchar(64) | 默认模型 |
| version | varchar(32) | 版本 |
| status | varchar(32) | 状态 |
| quota_rule | text | 配额规则 |
| default_params | json | 默认参数 |
| created_at | datetime | 创建时间 |
| updated_at | datetime | 更新时间 |
| is_deleted | tinyint | 逻辑删除 |

### skill_type
- coding
- document
- analysis
- design
- ops
- process

### status
- enabled
- disabled
- gray

---

# 3.13 技能工具关联表 skill_tool_rel

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| skill_id | varchar(64) | 技能ID |
| tool_id | varchar(64) | 工具ID |
| created_at | datetime | 创建时间 |

---

# 3.14 交付物表 deliverable

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| task_id | varchar(64) | 来源任务 |
| title | varchar(256) | 名称 |
| deliverable_type | varchar(32) | 类型 |
| content_ref | varchar(512) | 内容地址 |
| summary | text | 摘要 |
| submitter_avatar_id | varchar(64) | 提交分身 |
| risk_level | varchar(32) | 风险等级 |
| approval_status | varchar(32) | 审批状态 |
| archived_to_knowledge | tinyint | 是否归档知识 |
| created_at | datetime | 创建时间 |
| updated_at | datetime | 更新时间 |
| is_deleted | tinyint | 逻辑删除 |

### deliverable_type
- document
- code_package
- report
- config
- other

### approval_status
- draft
- reviewing
- approved
- rejected
- need_modify

---

# 3.15 审批单表 approval

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| deliverable_id | varchar(64) | 交付物ID |
| approval_type | varchar(32) | 审批类型 |
| submitter_avatar_id | varchar(64) | 提交分身 |
| decision_rule | varchar(32) | 决策规则 |
| status | varchar(32) | 状态 |
| final_decision | varchar(32) | 最终决策 |
| decision_reason | text | 决策原因 |
| submitted_at | datetime | 提交时间 |
| finished_at | datetime | 结束时间 |
| created_at | datetime | 创建时间 |

### approval_type
- code_review
- design_review
- ops_change
- report_approval

### decision_rule
- majority
- all_pass
- dual_confirm

### status
- pending_dispatch
- reviewing
- approved
- rejected
- need_modify

---

# 3.16 审批评审表 approval_review

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| approval_id | varchar(64) | 审批单ID |
| reviewer_avatar_id | varchar(64) | 评审分身 |
| opinion | varchar(32) | 评审意见 |
| opinion_content | text | 评审内容 |
| need_modify | tinyint | 是否要求修改 |
| created_at | datetime | 创建时间 |

### opinion
- approve
- reject
- need_modify

---

# 3.17 服务器表 server_instance

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| server_name | varchar(128) | 服务器名称 |
| env_type | varchar(32) | 环境类型 |
| connection_type | varchar(32) | 连接方式 |
| status | varchar(32) | 状态 |
| host | varchar(256) | 主机地址 |
| port | int | 端口 |
| business_line | varchar(128) | 所属业务线 |
| last_checked_at | datetime | 最近检测时间 |
| created_at | datetime | 创建时间 |

### env_type
- test
- staging
- production

### connection_type
- ssh
- api
- mcp

### status
- online
- offline
- controlled
- disabled

---

# 3.18 工具表 tool_endpoint

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| tool_name | varchar(128) | 工具名称 |
| tool_type | varchar(32) | 工具类型 |
| server_id | varchar(64) | 服务器ID |
| auth_type | varchar(32) | 鉴权类型 |
| risk_level | varchar(32) | 风险等级 |
| command_or_endpoint | text | 调用命令/接口 |
| input_schema | json | 输入定义 |
| output_schema | json | 输出定义 |
| timeout_seconds | int | 超时秒数 |
| retry_rule | varchar(128) | 重试规则 |
| status | varchar(32) | 状态 |
| audit_required | tinyint | 是否审计 |
| created_at | datetime | 创建时间 |
| updated_at | datetime | 更新时间 |

### tool_type
- ssh
- api
- mcp
- script

### auth_type
- key
- password
- token
- cert

### status
- enabled
- disabled
- gray

---

# 3.19 工具执行表 tool_execution

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| tool_id | varchar(64) | 工具ID |
| avatar_id | varchar(64) | 调用分身 |
| task_id | varchar(64) | 关联任务 |
| params_json | json | 输入参数 |
| status | varchar(32) | 执行状态 |
| output_summary | text | 输出摘要 |
| error_message | text | 错误信息 |
| started_at | datetime | 开始时间 |
| finished_at | datetime | 结束时间 |
| duration_ms | bigint | 耗时 |
| created_at | datetime | 创建时间 |

### status
- pending
- running
- success
- failed
- timeout
- stopped

---

# 3.20 工具执行日志表 tool_execution_log

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| execution_id | varchar(64) | 执行ID |
| log_level | varchar(16) | 日志级别 |
| content | text | 日志内容 |
| created_at | datetime | 时间 |

### log_level
- info
- warn
- error

---

# 3.21 触发器表 trigger_rule

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| trigger_name | varchar(128) | 名称 |
| trigger_type | varchar(32) | 类型 |
| condition_rule | json | 条件规则 |
| cron_expr | varchar(128) | cron表达式 |
| bound_avatar_id | varchar(64) | 绑定分身 |
| action_type | varchar(32) | 动作类型 |
| notify_channels_json | json | 通知渠道 |
| status | varchar(32) | 状态 |
| last_triggered_at | datetime | 最近触发时间 |
| created_at | datetime | 创建时间 |

### trigger_type
- im
- email
- web
- webhook
- cron
- monitor

### action_type
- create_task
- execute_directly
- send_notification

### status
- enabled
- disabled

---

# 3.22 触发日志表 trigger_log

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| trigger_id | varchar(64) | 触发器ID |
| trigger_payload | json | 触发载荷 |
| execution_result | varchar(32) | 执行结果 |
| error_message | text | 错误信息 |
| created_at | datetime | 触发时间 |

### execution_result
- success
- failed
- ignored

---

# 3.23 通知表 notification

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| notification_title | varchar(256) | 通知标题 |
| notification_type | varchar(32) | 类型 |
| target_type | varchar(32) | 目标类型 |
| target_id | varchar(64) | 目标ID |
| channel_type | varchar(32) | 渠道 |
| content | text | 内容 |
| delivery_status | varchar(32) | 送达状态 |
| sent_at | datetime | 发送时间 |
| created_at | datetime | 创建时间 |

### notification_type
- task
- approval
- report
- system
- alert

### channel_type
- feishu
- email
- sms
- webhook

### delivery_status
- pending
- success
- failed

---

# 3.24 报告模板表 report_template

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| template_name | varchar(128) | 模板名称 |
| scope | varchar(32) | 适用范围 |
| generate_cycle | varchar(32) | 生成周期 |
| approval_required | tinyint | 是否需审批 |
| structure_json | json | 模板结构 |
| output_channels_json | json | 输出渠道 |
| receiver_json | json | 接收对象 |
| status | varchar(32) | 状态 |
| created_at | datetime | 创建时间 |
| updated_at | datetime | 更新时间 |

### generate_cycle
- daily
- weekly
- monthly
- custom

### status
- enabled
- disabled

---

# 3.25 报告实例表 report_instance

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| template_id | varchar(64) | 模板ID |
| report_title | varchar(256) | 报告标题 |
| content_ref | varchar(512) | 内容地址 |
| status | varchar(32) | 状态 |
| generated_at | datetime | 生成时间 |
| sent_at | datetime | 发送时间 |
| created_at | datetime | 创建时间 |

### status
- generated
- pending_approval
- approved
- sent
- failed

---

# 3.26 角色表 sys_role

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| role_name | varchar(128) | 角色名 |
| scope | varchar(32) | 适用范围 |
| status | varchar(32) | 状态 |
| description | text | 描述 |
| created_at | datetime | 创建时间 |
| updated_at | datetime | 更新时间 |

---

# 3.27 权限表 sys_permission

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| permission_code | varchar(128) | 权限编码 |
| permission_name | varchar(128) | 权限名称 |
| module_name | varchar(64) | 模块名 |
| action_name | varchar(64) | 动作名 |
| risk_level | varchar(32) | 风险等级 |

---

# 3.28 角色权限关联表 sys_role_permission_rel

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| role_id | varchar(64) | 角色ID |
| permission_id | varchar(64) | 权限ID |

---

# 3.29 模型配置表 model_config

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| model_name | varchar(128) | 模型名 |
| scene_scope | varchar(128) | 场景范围 |
| cost_level | varchar(32) | 成本等级 |
| default_strategy | varchar(64) | 默认策略 |
| governance_rule | text | 治理规则 |
| status | varchar(32) | 状态 |
| created_at | datetime | 创建时间 |
| updated_at | datetime | 更新时间 |

### cost_level
- low
- medium
- high

### status
- enabled
- disabled

---

# 3.30 审计日志表 audit_log

| 字段名 | 类型 | 说明 |
|------|------|------|
| id | varchar(64) | 主键 |
| operator_type | varchar(32) | 操作人类型 |
| operator_id | varchar(64) | 操作人ID |
| module_name | varchar(64) | 模块名 |
| action_type | varchar(64) | 动作 |
| object_type | varchar(64) | 对象类型 |
| object_id | varchar(64) | 对象ID |
| request_payload | json | 请求快照 |
| response_payload | json | 响应快照 |
| result | varchar(32) | 结果 |
| risk_level | varchar(32) | 风险等级 |
| trace_id | varchar(128) | 链路追踪ID |
| created_at | datetime | 创建时间 |

### operator_type
- employee
- avatar
- system

### result
- success
- failed

---

# 四、关系梳理

## 4.1 核心关系

- 一个员工可以有多个分身
- 一个分身可以拥有多个技能
- 一个分身可以被授予多个知识/工具/技能资源
- 一个项目可以关联多个分身
- 一个项目可以包含多个任务
- 一个任务可以依赖多个任务
- 一个任务可以生成多个交付物
- 一个交付物对应一个审批主流程，可有多个评审意见
- 一个工具执行记录可关联一个任务和一个分身
- 一个触发器可以创建多个触发日志
- 一个报告模板可以生成多个报告实例

---

# 五、索引与性能建议

## 5.1 高频查询建议索引

- 任务表：`project_id + status`
- 任务表：`assignee_avatar_id + status`
- 审批表：`status + submitted_at`
- 工具执行表：`tool_id + status + started_at`
- 审计日志表：`module_name + created_at`
- 知识条目表：`status + category + created_at`

## 5.2 JSON字段建议

适合放 JSON 的字段：
- 标签数组
- 扩展属性
- 输入输出 schema
- 通知渠道列表
- 模板结构

不建议放 JSON 的字段：
- 高频过滤字段
- 高频 join 字段
- 强事务状态字段

---

# 六、实施建议

## 第一优先级建表

1. employee
2. avatar_agent
3. project
4. task
5. knowledge_item
6. skill
7. deliverable
8. approval
9. tool_endpoint
10. audit_log

## 第二优先级建表

1. trigger_rule
2. notification
3. report_template
4. report_instance
5. model_config
5. sys_role / sys_permission

---

# 七、结论

这份数据字典已经可以作为：

- 后端建库设计初稿
- ORM实体设计基础
- 接口字段约束参考
- 测试数据准备依据

如果继续深化，下一步最合适的是：

1. 输出 MySQL DDL 版
2. 输出字段级枚举字典版
3. 输出测试用例与验收标准版

---

🦐 *整理：小虾*
