-- 企业AI自动化平台 MySQL DDL
-- 版本: V1.0
-- 日期: 2026-04
-- 说明: 基于《企业AI自动化平台数据字典与表结构设计》生成

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE IF NOT EXISTS employee (
  id VARCHAR(64) NOT NULL COMMENT '主键',
  employee_no VARCHAR(64) DEFAULT NULL COMMENT '工号',
  employee_name VARCHAR(128) NOT NULL COMMENT '员工姓名',
  department_id VARCHAR(64) NOT NULL COMMENT '部门ID',
  department_name VARCHAR(128) NOT NULL COMMENT '部门名称',
  title VARCHAR(128) DEFAULT NULL COMMENT '岗位',
  mobile VARCHAR(32) DEFAULT NULL COMMENT '手机号',
  email VARCHAR(128) DEFAULT NULL COMMENT '邮箱',
  source_system VARCHAR(32) NOT NULL DEFAULT 'manual' COMMENT '来源系统',
  account_status VARCHAR(32) NOT NULL DEFAULT 'enabled' COMMENT '账号状态',
  manager_id VARCHAR(64) DEFAULT NULL COMMENT '直属上级',
  avatar_url VARCHAR(512) DEFAULT NULL COMMENT '头像',
  tags_json JSON DEFAULT NULL COMMENT '标签',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  created_by VARCHAR(64) DEFAULT NULL COMMENT '创建人',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  updated_by VARCHAR(64) DEFAULT NULL COMMENT '更新人',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  ext_json JSON DEFAULT NULL COMMENT '扩展字段',
  PRIMARY KEY (id),
  UNIQUE KEY uk_employee_no (employee_no),
  KEY idx_department_id (department_id),
  KEY idx_account_status (account_status),
  KEY idx_manager_id (manager_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='员工表';

CREATE TABLE IF NOT EXISTS avatar_agent (
  id VARCHAR(64) NOT NULL,
  avatar_name VARCHAR(128) NOT NULL,
  owner_employee_id VARCHAR(64) NOT NULL,
  avatar_type VARCHAR(32) NOT NULL DEFAULT 'general',
  role_desc TEXT NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'enabled',
  model_strategy VARCHAR(32) NOT NULL DEFAULT 'standard',
  prompt_profile TEXT DEFAULT NULL,
  tool_permission_level VARCHAR(32) DEFAULT 'low',
  can_spawn_subagents TINYINT NOT NULL DEFAULT 1,
  risk_level VARCHAR(32) NOT NULL DEFAULT 'low',
  last_active_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by VARCHAR(64) DEFAULT NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_by VARCHAR(64) DEFAULT NULL,
  is_deleted TINYINT NOT NULL DEFAULT 0,
  ext_json JSON DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_owner_employee_id (owner_employee_id),
  KEY idx_avatar_type (avatar_type),
  KEY idx_status (status),
  KEY idx_risk_level (risk_level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='分身表';

CREATE TABLE IF NOT EXISTS avatar_tag_rel (
  id VARCHAR(64) NOT NULL,
  avatar_id VARCHAR(64) NOT NULL,
  tag_name VARCHAR(64) NOT NULL,
  PRIMARY KEY (id),
  KEY idx_avatar_id (avatar_id),
  KEY idx_tag_name (tag_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='分身标签关联表';

CREATE TABLE IF NOT EXISTS avatar_skill_rel (
  id VARCHAR(64) NOT NULL,
  avatar_id VARCHAR(64) NOT NULL,
  skill_id VARCHAR(64) NOT NULL,
  grant_status VARCHAR(32) NOT NULL DEFAULT 'approved',
  granted_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  granted_by VARCHAR(64) DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_avatar_skill (avatar_id, skill_id),
  KEY idx_grant_status (grant_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='分身技能关联表';

CREATE TABLE IF NOT EXISTS avatar_authorization (
  id VARCHAR(64) NOT NULL,
  avatar_id VARCHAR(64) NOT NULL,
  resource_type VARCHAR(32) NOT NULL,
  resource_id VARCHAR(64) NOT NULL,
  permission_level VARCHAR(32) NOT NULL,
  approval_required TINYINT NOT NULL DEFAULT 0,
  approval_status VARCHAR(32) NOT NULL DEFAULT 'not_required',
  effective_at DATETIME DEFAULT NULL,
  expired_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by VARCHAR(64) DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_avatar_id (avatar_id),
  KEY idx_resource_type_resource_id (resource_type, resource_id),
  KEY idx_approval_status (approval_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='分身资源授权表';

CREATE TABLE IF NOT EXISTS project (
  id VARCHAR(64) NOT NULL,
  project_name VARCHAR(256) NOT NULL,
  project_code VARCHAR(128) DEFAULT NULL,
  project_desc TEXT DEFAULT NULL,
  owner_employee_id VARCHAR(64) NOT NULL,
  priority VARCHAR(32) NOT NULL,
  status VARCHAR(32) NOT NULL,
  progress_percent DECIMAL(5,2) DEFAULT NULL,
  start_date DATE DEFAULT NULL,
  end_date DATE DEFAULT NULL,
  actual_end_date DATE DEFAULT NULL,
  template_id VARCHAR(64) DEFAULT NULL,
  tags_json JSON DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by VARCHAR(64) DEFAULT NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_by VARCHAR(64) DEFAULT NULL,
  is_deleted TINYINT NOT NULL DEFAULT 0,
  ext_json JSON DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_owner_employee_id (owner_employee_id),
  KEY idx_status (status),
  KEY idx_priority (priority)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='项目表';

CREATE TABLE IF NOT EXISTS project_avatar_rel (
  id VARCHAR(64) NOT NULL,
  project_id VARCHAR(64) NOT NULL,
  avatar_id VARCHAR(64) NOT NULL,
  role_type VARCHAR(32) DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_project_avatar (project_id, avatar_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='项目分身关联表';

CREATE TABLE IF NOT EXISTS task (
  id VARCHAR(64) NOT NULL,
  project_id VARCHAR(64) DEFAULT NULL,
  task_title VARCHAR(256) NOT NULL,
  task_desc TEXT DEFAULT NULL,
  task_type VARCHAR(32) NOT NULL,
  source_type VARCHAR(32) NOT NULL,
  source_id VARCHAR(64) DEFAULT NULL,
  assignee_avatar_id VARCHAR(64) DEFAULT NULL,
  creator_id VARCHAR(64) NOT NULL,
  priority VARCHAR(32) NOT NULL,
  status VARCHAR(32) NOT NULL,
  due_at DATETIME DEFAULT NULL,
  started_at DATETIME DEFAULT NULL,
  completed_at DATETIME DEFAULT NULL,
  blocker_reason TEXT DEFAULT NULL,
  execution_strategy TEXT DEFAULT NULL,
  approval_required TINYINT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by VARCHAR(64) DEFAULT NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_by VARCHAR(64) DEFAULT NULL,
  is_deleted TINYINT NOT NULL DEFAULT 0,
  ext_json JSON DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_project_id (project_id),
  KEY idx_assignee_avatar_id (assignee_avatar_id),
  KEY idx_status (status),
  KEY idx_priority (priority),
  KEY idx_due_at (due_at),
  KEY idx_project_status (project_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务表';

CREATE TABLE IF NOT EXISTS task_dependency (
  id VARCHAR(64) NOT NULL,
  task_id VARCHAR(64) NOT NULL,
  dependency_task_id VARCHAR(64) NOT NULL,
  dependency_type VARCHAR(32) NOT NULL DEFAULT 'finish_to_start',
  PRIMARY KEY (id),
  UNIQUE KEY uk_task_dependency (task_id, dependency_task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务依赖表';

CREATE TABLE IF NOT EXISTS task_comment (
  id VARCHAR(64) NOT NULL,
  task_id VARCHAR(64) NOT NULL,
  commenter_type VARCHAR(32) NOT NULL,
  commenter_id VARCHAR(64) NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_task_id (task_id),
  KEY idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务评论表';

CREATE TABLE IF NOT EXISTS knowledge_item (
  id VARCHAR(64) NOT NULL,
  title VARCHAR(256) NOT NULL,
  content LONGTEXT NOT NULL,
  summary TEXT DEFAULT NULL,
  category VARCHAR(128) NOT NULL,
  source_type VARCHAR(32) NOT NULL,
  source_ref_id VARCHAR(64) DEFAULT NULL,
  tags_json JSON DEFAULT NULL,
  status VARCHAR(32) NOT NULL,
  review_status VARCHAR(32) DEFAULT NULL,
  reviewer_id VARCHAR(64) DEFAULT NULL,
  vector_status VARCHAR(32) DEFAULT NULL,
  scope VARCHAR(32) NOT NULL,
  created_by VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  is_deleted TINYINT NOT NULL DEFAULT 0,
  ext_json JSON DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_status_category_created (status, category, created_at),
  KEY idx_review_status (review_status),
  KEY idx_scope (scope)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识条目表';

CREATE TABLE IF NOT EXISTS skill (
  id VARCHAR(64) NOT NULL,
  skill_name VARCHAR(128) NOT NULL,
  skill_type VARCHAR(32) NOT NULL,
  description TEXT NOT NULL,
  input_schema JSON DEFAULT NULL,
  output_schema JSON DEFAULT NULL,
  default_model VARCHAR(64) DEFAULT NULL,
  version VARCHAR(32) NOT NULL,
  status VARCHAR(32) NOT NULL,
  quota_rule TEXT DEFAULT NULL,
  default_params JSON DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  is_deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_skill_type (skill_type),
  KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='技能表';

CREATE TABLE IF NOT EXISTS skill_tool_rel (
  id VARCHAR(64) NOT NULL,
  skill_id VARCHAR(64) NOT NULL,
  tool_id VARCHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_skill_tool (skill_id, tool_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='技能工具关联表';

CREATE TABLE IF NOT EXISTS deliverable (
  id VARCHAR(64) NOT NULL,
  task_id VARCHAR(64) NOT NULL,
  title VARCHAR(256) NOT NULL,
  deliverable_type VARCHAR(32) NOT NULL,
  content_ref VARCHAR(512) DEFAULT NULL,
  summary TEXT DEFAULT NULL,
  submitter_avatar_id VARCHAR(64) NOT NULL,
  risk_level VARCHAR(32) NOT NULL,
  approval_status VARCHAR(32) NOT NULL,
  archived_to_knowledge TINYINT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  is_deleted TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_task_id (task_id),
  KEY idx_approval_status (approval_status),
  KEY idx_risk_level (risk_level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='交付物表';

CREATE TABLE IF NOT EXISTS approval (
  id VARCHAR(64) NOT NULL,
  deliverable_id VARCHAR(64) NOT NULL,
  approval_type VARCHAR(32) NOT NULL,
  submitter_avatar_id VARCHAR(64) NOT NULL,
  decision_rule VARCHAR(32) NOT NULL,
  status VARCHAR(32) NOT NULL,
  final_decision VARCHAR(32) DEFAULT NULL,
  decision_reason TEXT DEFAULT NULL,
  submitted_at DATETIME NOT NULL,
  finished_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_deliverable_id (deliverable_id),
  KEY idx_status_submitted_at (status, submitted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='审批单表';

CREATE TABLE IF NOT EXISTS approval_review (
  id VARCHAR(64) NOT NULL,
  approval_id VARCHAR(64) NOT NULL,
  reviewer_avatar_id VARCHAR(64) NOT NULL,
  opinion VARCHAR(32) NOT NULL,
  opinion_content TEXT DEFAULT NULL,
  need_modify TINYINT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_approval_id (approval_id),
  KEY idx_reviewer_avatar_id (reviewer_avatar_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='审批评审表';

CREATE TABLE IF NOT EXISTS server_instance (
  id VARCHAR(64) NOT NULL,
  server_name VARCHAR(128) NOT NULL,
  env_type VARCHAR(32) NOT NULL,
  connection_type VARCHAR(32) NOT NULL,
  status VARCHAR(32) NOT NULL,
  host VARCHAR(256) DEFAULT NULL,
  port INT DEFAULT NULL,
  business_line VARCHAR(128) DEFAULT NULL,
  last_checked_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_status (status),
  KEY idx_env_type (env_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='服务器表';

CREATE TABLE IF NOT EXISTS tool_endpoint (
  id VARCHAR(64) NOT NULL,
  tool_name VARCHAR(128) NOT NULL,
  tool_type VARCHAR(32) NOT NULL,
  server_id VARCHAR(64) DEFAULT NULL,
  auth_type VARCHAR(32) DEFAULT NULL,
  risk_level VARCHAR(32) NOT NULL,
  command_or_endpoint TEXT NOT NULL,
  input_schema JSON DEFAULT NULL,
  output_schema JSON DEFAULT NULL,
  timeout_seconds INT DEFAULT NULL,
  retry_rule VARCHAR(128) DEFAULT NULL,
  status VARCHAR(32) NOT NULL,
  audit_required TINYINT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_server_id (server_id),
  KEY idx_tool_type (tool_type),
  KEY idx_status (status),
  KEY idx_risk_level (risk_level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工具表';

CREATE TABLE IF NOT EXISTS tool_execution (
  id VARCHAR(64) NOT NULL,
  tool_id VARCHAR(64) NOT NULL,
  avatar_id VARCHAR(64) NOT NULL,
  task_id VARCHAR(64) DEFAULT NULL,
  params_json JSON DEFAULT NULL,
  status VARCHAR(32) NOT NULL,
  output_summary TEXT DEFAULT NULL,
  error_message TEXT DEFAULT NULL,
  started_at DATETIME DEFAULT NULL,
  finished_at DATETIME DEFAULT NULL,
  duration_ms BIGINT DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_tool_status_started (tool_id, status, started_at),
  KEY idx_avatar_id (avatar_id),
  KEY idx_task_id (task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工具执行表';

CREATE TABLE IF NOT EXISTS tool_execution_log (
  id VARCHAR(64) NOT NULL,
  execution_id VARCHAR(64) NOT NULL,
  log_level VARCHAR(16) NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_execution_id (execution_id),
  KEY idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工具执行日志表';

CREATE TABLE IF NOT EXISTS trigger_rule (
  id VARCHAR(64) NOT NULL,
  trigger_name VARCHAR(128) NOT NULL,
  trigger_type VARCHAR(32) NOT NULL,
  condition_rule JSON DEFAULT NULL,
  cron_expr VARCHAR(128) DEFAULT NULL,
  bound_avatar_id VARCHAR(64) DEFAULT NULL,
  action_type VARCHAR(32) NOT NULL,
  notify_channels_json JSON DEFAULT NULL,
  status VARCHAR(32) NOT NULL,
  last_triggered_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_trigger_type (trigger_type),
  KEY idx_status (status),
  KEY idx_bound_avatar_id (bound_avatar_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='触发器表';

CREATE TABLE IF NOT EXISTS trigger_log (
  id VARCHAR(64) NOT NULL,
  trigger_id VARCHAR(64) NOT NULL,
  trigger_payload JSON DEFAULT NULL,
  execution_result VARCHAR(32) NOT NULL,
  error_message TEXT DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_trigger_id (trigger_id),
  KEY idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='触发日志表';

CREATE TABLE IF NOT EXISTS notification (
  id VARCHAR(64) NOT NULL,
  notification_title VARCHAR(256) NOT NULL,
  notification_type VARCHAR(32) NOT NULL,
  target_type VARCHAR(32) NOT NULL,
  target_id VARCHAR(64) NOT NULL,
  channel_type VARCHAR(32) NOT NULL,
  content TEXT NOT NULL,
  delivery_status VARCHAR(32) NOT NULL,
  sent_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_target (target_type, target_id),
  KEY idx_delivery_status (delivery_status),
  KEY idx_sent_at (sent_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='通知表';

CREATE TABLE IF NOT EXISTS report_template (
  id VARCHAR(64) NOT NULL,
  template_name VARCHAR(128) NOT NULL,
  scope VARCHAR(32) NOT NULL,
  generate_cycle VARCHAR(32) NOT NULL,
  approval_required TINYINT NOT NULL DEFAULT 0,
  structure_json JSON DEFAULT NULL,
  output_channels_json JSON DEFAULT NULL,
  receiver_json JSON DEFAULT NULL,
  status VARCHAR(32) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_scope (scope),
  KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='报告模板表';

CREATE TABLE IF NOT EXISTS report_instance (
  id VARCHAR(64) NOT NULL,
  template_id VARCHAR(64) NOT NULL,
  report_title VARCHAR(256) NOT NULL,
  content_ref VARCHAR(512) DEFAULT NULL,
  status VARCHAR(32) NOT NULL,
  generated_at DATETIME DEFAULT NULL,
  sent_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_template_id (template_id),
  KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='报告实例表';

CREATE TABLE IF NOT EXISTS sys_role (
  id VARCHAR(64) NOT NULL,
  role_name VARCHAR(128) NOT NULL,
  scope VARCHAR(32) NOT NULL,
  status VARCHAR(32) NOT NULL,
  description TEXT DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

CREATE TABLE IF NOT EXISTS sys_permission (
  id VARCHAR(64) NOT NULL,
  permission_code VARCHAR(128) NOT NULL,
  permission_name VARCHAR(128) NOT NULL,
  module_name VARCHAR(64) NOT NULL,
  action_name VARCHAR(64) NOT NULL,
  risk_level VARCHAR(32) DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_permission_code (permission_code),
  KEY idx_module_name (module_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='权限表';

CREATE TABLE IF NOT EXISTS sys_role_permission_rel (
  id VARCHAR(64) NOT NULL,
  role_id VARCHAR(64) NOT NULL,
  permission_id VARCHAR(64) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_role_permission (role_id, permission_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色权限关联表';

CREATE TABLE IF NOT EXISTS model_config (
  id VARCHAR(64) NOT NULL,
  model_name VARCHAR(128) NOT NULL,
  scene_scope VARCHAR(128) DEFAULT NULL,
  cost_level VARCHAR(32) NOT NULL,
  default_strategy VARCHAR(64) DEFAULT NULL,
  governance_rule TEXT DEFAULT NULL,
  status VARCHAR(32) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_status (status),
  KEY idx_cost_level (cost_level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='模型配置表';

CREATE TABLE IF NOT EXISTS audit_log (
  id VARCHAR(64) NOT NULL,
  operator_type VARCHAR(32) NOT NULL,
  operator_id VARCHAR(64) NOT NULL,
  module_name VARCHAR(64) NOT NULL,
  action_type VARCHAR(64) NOT NULL,
  object_type VARCHAR(64) DEFAULT NULL,
  object_id VARCHAR(64) DEFAULT NULL,
  request_payload JSON DEFAULT NULL,
  response_payload JSON DEFAULT NULL,
  result VARCHAR(32) NOT NULL,
  risk_level VARCHAR(32) DEFAULT NULL,
  trace_id VARCHAR(128) DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_module_created (module_name, created_at),
  KEY idx_operator_id (operator_id),
  KEY idx_result (result),
  KEY idx_trace_id (trace_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='审计日志表';

SET FOREIGN_KEY_CHECKS = 1;
