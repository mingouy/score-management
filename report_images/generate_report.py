#!/usr/bin/env python3
"""Generate the complete lab report .docx for score-management project (improved version)."""

import os
from docx import Document
from docx.shared import Inches, Pt, Cm, RGBColor, Emu
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.section import WD_ORIENT
from docx.oxml.ns import qn, nsdecls
from docx.oxml import parse_xml

IMG_DIR = r'D:\score-management\report_images'
OUTPUT = r'D:\score-management\lab_report.docx'  # ASCII-safe name

doc = Document()

# Default font for entire document
style = doc.styles['Normal']
style.font.name = 'Microsoft YaHei'
style.font.size = Pt(10.5)
style.paragraph_format.line_spacing = 1.5
style.paragraph_format.space_after = Pt(4)
# Set East Asian font
rPr = style.element.get_or_add_rPr()
rFonts = rPr.find(qn('w:rFonts'))
if rFonts is None:
    rFonts = parse_xml(f'<w:rFonts {nsdecls("w")} w:eastAsia="Microsoft YaHei"/>')
    rPr.append(rFonts)
else:
    rFonts.set(qn('w:eastAsia'), 'Microsoft YaHei')

# Configure heading styles
for level in range(1, 4):
    hs = doc.styles[f'Heading {level}']
    hs.font.name = 'Microsoft YaHei'
    hs.font.color.rgb = RGBColor(0x1A, 0x47, 0x8A)
    hPr = hs.element.get_or_add_rPr()
    hFonts = hPr.find(qn('w:rFonts'))
    if hFonts is None:
        hFonts = parse_xml(f'<w:rFonts {nsdecls("w")} w:eastAsia="Microsoft YaHei"/>')
        hPr.append(hFonts)
    else:
        hFonts.set(qn('w:eastAsia'), 'Microsoft YaHei')

# ============================================================
# Helper functions
# ============================================================

def set_cell_shading(cell, color):
    shading_elm = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{color}"/>')
    cell._tc.get_or_add_tcPr().append(shading_elm)

def add_table(doc, headers, rows, col_widths=None):
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.style = 'Table Grid'
    for i, h in enumerate(headers):
        cell = table.rows[0].cells[i]
        cell.text = ''
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = p.add_run(h)
        run.bold = True
        run.font.size = Pt(9)
        run.font.name = 'Microsoft YaHei'
        set_cell_shading(cell, 'D9E2F3')
    for r_idx, row_data in enumerate(rows):
        for c_idx, val in enumerate(row_data):
            cell = table.rows[r_idx + 1].cells[c_idx]
            cell.text = ''
            p = cell.paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            run = p.add_run(str(val))
            run.font.size = Pt(9)
            run.font.name = 'Microsoft YaHei'
    if col_widths:
        for i, w in enumerate(col_widths):
            for row in table.rows:
                row.cells[i].width = Cm(w)
    return table

def add_para(text, bold=False, indent=True, size=Pt(10.5)):
    p = doc.add_paragraph()
    if indent:
        p.paragraph_format.first_line_indent = Cm(0.7)
    run = p.add_run(text)
    run.font.size = size
    run.font.name = 'Microsoft YaHei'
    run.bold = bold
    return p

def add_bullet(text, bold_label=None):
    p = doc.add_paragraph()
    p.paragraph_format.left_indent = Cm(1.0)
    p.paragraph_format.space_after = Pt(2)
    if bold_label:
        r = p.add_run(bold_label)
        r.bold = True
        r.font.size = Pt(10.5)
        r.font.name = 'Microsoft YaHei'
        r2 = p.add_run(text)
        r2.font.size = Pt(10.5)
        r2.font.name = 'Microsoft YaHei'
    else:
        r = p.add_run(text)
        r.font.size = Pt(10.5)
        r.font.name = 'Microsoft YaHei'
    return p

def add_code_block(code_lines):
    """Add formatted code block - each line as separate paragraph for correct line breaks."""
    for line in code_lines.split('\n'):
        p = doc.add_paragraph()
        p.paragraph_format.left_indent = Cm(1.0)
        p.paragraph_format.space_before = Pt(0)
        p.paragraph_format.space_after = Pt(0)
        p.paragraph_format.line_spacing = WD_LINE_SPACING.SINGLE
        run = p.add_run(line)
        run.font.size = Pt(8)
        run.font.name = 'Courier New'
        run.font.color.rgb = RGBColor(0x33, 0x33, 0x33)

def add_image(img_file, caption, width=Inches(5.2)):
    path = os.path.join(IMG_DIR, img_file)
    if not os.path.exists(path):
        add_para(f'[图片缺失: {img_file}]', bold=True)
        return
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(6)
    run = p.add_run()
    run.add_picture(path, width=width)
    cap = doc.add_paragraph()
    cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    cap.paragraph_format.space_after = Pt(8)
    r = cap.add_run(caption)
    r.font.size = Pt(9)
    r.font.name = 'Microsoft YaHei'
    r.italic = True

def add_page_number(doc):
    """Add page number to footer."""
    for section in doc.sections:
        footer = section.footer
        footer.is_linked_to_previous = False
        p = footer.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = p.add_run()
        fldChar1 = parse_xml(f'<w:fldChar {nsdecls("w")} w:fldCharType="begin"/>')
        run._element.append(fldChar1)
        run2 = p.add_run()
        instrText = parse_xml(f'<w:instrText {nsdecls("w")} xml:space="preserve"> PAGE </w:instrText>')
        run2._element.append(instrText)
        run3 = p.add_run()
        fldChar2 = parse_xml(f'<w:fldChar {nsdecls("w")} w:fldCharType="end"/>')
        run3._element.append(fldChar2)

def add_heading(text, level=1):
    h = doc.add_heading(text, level=level)
    return h

def add_heading_line(text):
    """Add a thin line after heading for visual separation."""
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(6)
    pPr = p._element.get_or_add_pPr()
    pBdr = parse_xml(
        f'<w:pBdr {nsdecls("w")}>'
        f'  <w:bottom w:val="single" w:sz="4" w:space="1" w:color="1A478A"/>'
        f'</w:pBdr>'
    )
    pPr.append(pBdr)

# ============================================================
# COVER PAGE
# ============================================================
for _ in range(5):
    doc.add_paragraph()

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = p.add_run('Java Web 课程设计')
run.font.size = Pt(14)
run.font.name = 'Microsoft YaHei'
run.font.color.rgb = RGBColor(0x66, 0x66, 0x66)

doc.add_paragraph()

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_after = Pt(20)
run = p.add_run('实  验  报  告')
run.font.size = Pt(30)
run.bold = True
run.font.name = 'Microsoft YaHei'
run.font.color.rgb = RGBColor(0x1A, 0x47, 0x8A)

# Decorative line
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
pPr = p._element.get_or_add_pPr()
pBdr = parse_xml(
    f'<w:pBdr {nsdecls("w")}>'
    f'  <w:bottom w:val="single" w:sz="12" w:space="1" w:color="1A478A"/>'
    f'</w:pBdr>'
)
pPr.append(pBdr)

doc.add_paragraph()

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_after = Pt(8)
run = p.add_run('高校成绩管理系统')
run.font.size = Pt(20)
run.font.name = 'Microsoft YaHei'
run.font.color.rgb = RGBColor(0x33, 0x33, 0x33)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = p.add_run('Score Management System')
run.font.size = Pt(12)
run.font.name = 'Microsoft YaHei'
run.font.color.rgb = RGBColor(0x99, 0x99, 0x99)
run.italic = True

for _ in range(5):
    doc.add_paragraph()

metadata = [
    ('课程名称', 'Java Web 应用开发'),
    ('项目名称', '高校成绩管理系统'),
    ('技术栈', 'Spring Boot 3 + Vue 3 + MySQL + JWT'),
    ('开发环境', 'IntelliJ IDEA + VSCode + MySQL Workbench'),
    ('提交日期', '2026年6月'),
]
for label, value in metadata:
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(6)
    r1 = p.add_run(f'{label}：')
    r1.bold = True
    r1.font.size = Pt(11)
    r1.font.name = 'Microsoft YaHei'
    r2 = p.add_run(value)
    r2.font.size = Pt(11)
    r2.font.name = 'Microsoft YaHei'

doc.add_page_break()

# ============================================================
# TABLE OF CONTENTS (auto TOC field)
# ============================================================
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = p.add_run('目  录')
run.bold = True
run.font.size = Pt(16)
run.font.name = 'Microsoft YaHei'
run.font.color.rgb = RGBColor(0x1A, 0x47, 0x8A)

# Insert a TOC field
p = doc.add_paragraph()
run = p.add_run()
fldChar1 = parse_xml(f'<w:fldChar {nsdecls("w")} w:fldCharType="begin"/>')
run._element.append(fldChar1)
run2 = p.add_run()
instrText = parse_xml(f'<w:instrText {nsdecls("w")} xml:space="preserve"> TOC \\o "1-2" \\h \\z \\u </w:instrText>')
run2._element.append(instrText)
run3 = p.add_run()
fldChar2 = parse_xml(f'<w:fldChar {nsdecls("w")} w:fldCharType="separate"/>')
run3._element.append(fldChar2)
run4 = p.add_run('[请在Word中右键此处 → 更新域 以生成目录]')
run4.font.size = Pt(9)
run4.font.color.rgb = RGBColor(0x99, 0x99, 0x99)
run5 = p.add_run()
fldChar3 = parse_xml(f'<w:fldChar {nsdecls("w")} w:fldCharType="end"/>')
run5._element.append(fldChar3)

# Manual TOC text as fallback
add_para('（在Word中右键上方灰色文字 → 选择"更新域" → "更新整个目录" 即可自动生成。', size=Pt(9))
add_para('以下是手动列出的章节结构，供参考：', size=Pt(9))
doc.add_paragraph()

toc_items = [
    ('一、摘要', 1),
    ('二、引言', 1),
    ('三、需求分析', 1),
    ('  3.1 功能需求', 2),
    ('  3.2 非功能需求', 2),
    ('四、系统设计', 1),
    ('  4.1 系统架构', 2),
    ('  4.2 技术选型', 2),
    ('  4.3 数据库设计', 2),
    ('  4.4 后端设计', 2),
    ('  4.5 前端设计', 2),
    ('五、核心功能实现', 1),
    ('  5.1 登录与认证', 2),
    ('  5.2 成绩录入与提交', 2),
    ('  5.3 成绩申诉处理', 2),
    ('  5.4 数据初始化', 2),
    ('六、系统测试', 1),
    ('七、总结与展望', 1),
    ('参考文献', 1),
]
for item, level in toc_items:
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(2)
    if level == 1:
        r = p.add_run(item)
        r.bold = True
        r.font.size = Pt(11)
    else:
        r = p.add_run(item)
        r.font.size = Pt(10)
    r.font.name = 'Microsoft YaHei'

doc.add_page_break()

# ============================================================
# 一、摘要
# ============================================================
add_heading('一、摘要', level=1)
add_heading_line('')

add_para(
    '本系统是一个基于 Spring Boot 3 + Vue 3 前后端分离架构的高校成绩管理系统，'
    '旨在为高校提供一套完整的成绩管理解决方案。系统支持三种角色：管理员、教师和学生，'
    '涵盖用户管理、基础数据管理（学院、专业、班级、课程、学期）、教师授课管理、'
    '学生成绩录入与提交、成绩查询与统计、成绩申诉处理等核心业务功能。'
    '后端采用 Spring Boot 3 + MyBatis-Plus + MySQL，实现 JWT 无状态认证、'
    'BCrypt 密码加密、逻辑删除、N+1 查询优化等特性；'
    '前端采用 Vue 3 + Element Plus + Pinia + Axios，实现响应式界面、'
    '路由权限控制、状态持久化等能力。系统具有良好的可扩展性和可维护性，'
    '适用于高校教务管理场景。'
)

# ============================================================
# 二、引言
# ============================================================
add_heading('二、引言', level=1)
add_heading_line('')

add_para(
    '随着高校招生规模的不断扩大，传统的纸质成绩管理方式已无法满足现代高校的教务管理需求。'
    '成绩管理涉及多角色协同操作：教师录入成绩、学生查询成绩和发起申诉、'
    '管理员进行系统维护和数据管理。一个高效、稳定、安全的在线成绩管理系统'
    '对于提升教务工作效率具有重要意义。'
)
add_para(
    '本系统采用当前主流的 Java Web 技术栈——Spring Boot 3 + Vue 3 前后端分离架构进行开发。'
    '后端使用 Spring Boot 3 作为应用框架，MyBatis-Plus 简化数据访问层开发，'
    'MySQL 存储业务数据，JWT 实现无状态认证；'
    '前端使用 Vue 3 组合式 API + Element Plus 组件库 + Pinia 状态管理。'
    '系统设计遵循 RESTful API 规范，统一响应格式，具备良好的接口可读性。'
)
add_para(
    '本实验报告将全面介绍该系统的需求分析、系统设计、核心功能实现、'
    '测试验证及总结展望，重点阐述关键设计决策和实现技术细节。'
)

# ============================================================
# 三、需求分析
# ============================================================
add_heading('三、需求分析', level=1)
add_heading_line('')

add_heading('3.1 功能需求', level=2)
add_para('系统按用户角色分为三端，各角色具有不同的功能权限：')

add_para('（1）管理员端：', bold=True)
add_bullet('系统概况查看（各类统计数据）')
add_bullet('用户管理（管理员/教师/学生的增删改查、状态管理、密码重置）')
add_bullet('基础数据管理（学院、专业、班级、课程、学期的 CRUD）')
add_bullet('授课管理（教师-课程-班级-学期的分配）')
add_bullet('成绩总览（查看所有已提交成绩，支持 CSV 导出）')
add_bullet('申诉处理（审核学生的成绩申诉，通过或驳回）')
add_bullet('数据初始化（自动生成测试数据）')

add_para('（2）教师端：', bold=True)
add_bullet('我的课程（查看所授课程列表，含班级和学生人数）')
add_bullet('成绩录入（为指定课程/班级/学期的学生录入平时成绩和期末成绩，支持暂存和提交）')
add_bullet('成绩统计（查看指定课程的平均分、及格率、分数段分布）')

add_para('（3）学生端：', bold=True)
add_bullet('成绩查询（查看个人各科成绩，含 GPA 和排名）')
add_bullet('成绩申诉（对某科成绩提交申诉，查看申诉处理结果）')
add_bullet('个人信息（查看/编辑个人资料，修改密码）')

add_heading('3.2 非功能需求', level=2)
add_para('（1）安全性：用户密码采用 BCrypt 加密存储，登录认证采用 JWT 无状态令牌，'
         '接口需携带有效令牌才能访问；异常信息不向客户端泄露 SQL 细节。')
add_para('（2）性能：教师课程列表需避免 N+1 查询问题，成绩申诉列表采用批量关联查询。')
add_para('（3）可维护性：采用 MVC 分层架构，全局异常统一处理，统一响应格式。')
add_para('（4）数据完整性：软删除机制保留历史数据，复合唯一索引允许软删除后重新创建同名用户。')

# ============================================================
# 四、系统设计
# ============================================================
add_heading('四、系统设计', level=1)
add_heading_line('')

add_heading('4.1 系统架构', level=2)
add_para(
    '系统采用前后端分离架构。前端 Vue 3 SPA 通过 Axios 调用后端 RESTful API，'
    '开发时由 Vite 代理转发请求到 Spring Boot 后端。'
    '后端遵循 Controller-Service-Mapper 三层架构，MyBatis-Plus 作为 ORM 框架。'
    '系统架���如图1所示。'
)
add_image('architecture.png', '图1 系统架构图')

add_heading('4.2 技术选型', level=2)
headers = ['层次', '技术', '版本', '说明']
rows = [
    ['后端框架', 'Spring Boot', '3.x', '自动配置、内嵌 Tomcat'],
    ['ORM 框架', 'MyBatis-Plus', '3.5.15', '通用 CRUD、分页、逻辑删除'],
    ['数据库', 'MySQL', '8.x', '关系型数据库'],
    ['认证', 'JWT', '—', '无状态令牌认证，7天有效期'],
    ['密码加密', 'BCrypt', '—', '加盐哈希，安全可靠'],
    ['前端框架', 'Vue 3', '3.4+', '组合式 API、响应式'],
    ['UI 组件', 'Element Plus', '2.7+', '企业级 UI 组件库'],
    ['状态管理', 'Pinia', '2.1+', '轻量级状态管理，localStorage 持久化'],
    ['HTTP 客户端', 'Axios', '1.7+', '拦截器、JWT 自动注入'],
    ['构建工具', 'Vite', '5.x', '快速构建与热更新'],
    ['工具库', 'Lombok', '—', '简化 Java Bean，减少样板代码'],
    ['工具库', 'Hutool', '5.8.38', '集合、字符串等工具方法'],
]
add_table(doc, headers, rows)
doc.add_paragraph()

add_heading('4.3 数据库设计', level=2)
add_para(
    '系统共设计 10 张数据库表，关系如图2所示。核心设计思路：'
    '所有用户统一存储在 sys_user 表中（通过 role 字段区分管理员/教师/学生），'
    '学生特有的扩展信息（学号、班级、性别、入学年份）存储在 student_info 表中，'
    '避免单表字段过多产生大量空值。'
)
add_image('er_diagram.png', '图2 数据库E-R关系图')

add_para('各表详细结构如下：', bold=True)

tables_info = [
    ('sys_user（用户表）', ['id (PK)', 'username', 'password (BCrypt)', 'name', 'role (1/2/3)', 'status (0/1)', 'deleted', 'create_time', 'update_time']),
    ('student_info（学生信息表）', ['id (PK)', 'user_id (FK)', 'clazz_id (FK)', 'student_no', 'gender', 'enrollment_year', 'deleted']),
    ('college（学院表）', ['id (PK)', 'college_name', 'deleted']),
    ('major（专业表）', ['id (PK)', 'major_name', 'college_id (FK)', 'deleted']),
    ('clazz（班级表）', ['id (PK)', 'clazz_name', 'major_id (FK)', 'deleted']),
    ('course（课程表）', ['id (PK)', 'course_name', 'course_no', 'credit', 'deleted']),
    ('semester（学期表）', ['id (PK)', 'semester_name', 'status (0/1/2)', 'deleted']),
    ('teacher_course（授课表）', ['id (PK)', 'teacher_id (FK)', 'course_id (FK)', 'clazz_id (FK)', 'semester_id (FK)', 'deleted']),
    ('student_score（成绩表）', ['id (PK)', 'student_id (FK)', 'course_id (FK)', 'semester_id (FK)', 'teacher_id (FK)', 'usual_score', 'exam_score', 'total_score', 'status (暂存/提交)', 'deleted']),
    ('score_appeal（申诉表）', ['id (PK)', 'student_id (FK)', 'score_id (FK)', 'reason', 'status (待处理/通过/驳回)', 'reply', 'create_time']),
]
for tname, cols in tables_info:
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(1)
    r = p.add_run(f'{tname}：')
    r.bold = True
    r.font.size = Pt(9.5)
    r.font.name = 'Microsoft YaHei'
    r2 = p.add_run(', '.join(cols))
    r2.font.size = Pt(9)
    r2.font.name = 'Microsoft YaHei'

doc.add_paragraph()
add_para(
    '关键设计决策：所有业务表均采用逻辑删除（deleted 字段，0-正常/1-删除），'
    '由 MyBatis-Plus 的 @TableLogic 注解自动过滤。'
    '唯一索引采用复合索引 (username, deleted)，允许软删除记录与正常记录共存相同用户名。'
    '成绩表（student_score）不级联逻辑删除，即使用户被删除，其成绩记录仍保留。'
)

add_heading('4.4 后端设计', level=2)
add_para(
    '后端采用标准的 MVC 分层架构：Controller 层接收 HTTP 请求并返回统一格式的 Result<T> 响应；'
    'Service 层封装业务逻辑；Mapper 层（MyBatis-Plus BaseMapper）负责数据访问。'
    '此外，系统设计了以下关键基础设施：'
)
add_para('（1）JWT 认证拦截器（JwtInterceptor）：实现 HandlerInterceptor 接口，'
         '拦截所有 /api/** 请求（排除 /auth/login），从 Authorization 头解析 JWT，'
         '提取 userId 和 role 存入 ThreadLocal（UserContext），在请求完成后清理。')
add_para('（2）全局异常处理器（GlobalExceptionHandler）：使用 @RestControllerAdvice，'
         '统一捕获各类异常。对 DuplicateKeyException 返回"数据重复"，'
         '对 DataIntegrityViolationException 返回"该数据已被其他记录引用"，'
         '不向客户端泄露 SQL 细节。')
add_para('（3）统一响应类 Result<T>：包含 code（200成功/400参数错误/500服务器错误）、'
         'message 和 data 三个字段，所有 API 均返回此格式。')
add_para('（4）N+1 查询优化：在 TeacherController.getMyCourses 和 ScoreAppealController.page 中，'
         '使用批量查询 + Map 映射替代循环单查，将查询次数从 4N 降至固定 4 次。')

add_image('jwt_flow.png', '图3 JWT认证流程图')

add_heading('4.5 前端设计', level=2)
add_para(
    '前端使用 Vue 3 组合式 API + Element Plus 构建 SPA 应用。'
    '路由采用 hash 模式（createWebHashHistory），三层布局：AdminLayout、'
    'TeacherLayout、StudentLayout 分别对应三种角色。'
    '在 router.beforeEach 导航守卫中检查登录状态和角色权限，'
    '未登录跳到 /login，角色不匹配跳到对应角色首页。'
)
add_para(
    '状态管理使用 Pinia，user store 保存用户信息（token、role、name、userId），'
    '同步写 localStorage 实现持久化。所有 API 请求通过 request.js 封装的 Axios 实例发送，'
    '请求拦截器自动注入 JWT 令牌，响应拦截器统一处理错误和 401 跳转。'
    '每个业务模块对应独立的 API 文件（user.js、score.js 等），共封装 47 个 API 端点。'
)
add_para(
    '关键页面包括：管理员端的用户管理（含角色筛选和状态开关）、'
    '成绩总览（支持 CSV 导出）；教师端的课程列表、成绩录入（暂存/提交两阶段）和成绩统计；'
    '学生端的成绩查询（含 GPA 和排名）、申诉提交与查看、个人信息编辑。'
)

# ============================================================
# 五、核心功能实现
# ============================================================
add_heading('五、核心功能实现', level=1)
add_heading_line('')

add_heading('5.1 登录与认证', level=2)
add_para(
    '登录流程：前端 POST /auth/login 提交用户名密码 → 后端查询用户 → '
    'BCrypt 验证密码 → JwtUtil 生成 7 天有效期的 JWT → 返回 token + 用户信息。'
    '关键代码：'
)
add_code_block(
    '// JwtUtil - 生成 Token'
)
add_code_block(
    'public static String generateToken(Integer userId, Integer role) {'
)
add_code_block(
    '    return Jwts.builder()'
)
add_code_block(
    '        .claim("userId", userId)'
)
add_code_block(
    '        .claim("role", role)'
)
add_code_block(
    '        .setExpiration(new Date(System.currentTimeMillis() + 7*24*3600*1000))'
)
add_code_block(
    '        .signWith(SignatureAlgorithm.HS256, SECRET)'
)
add_code_block(
    '        .compact();'
)
add_code_block(
    '}'
)
doc.add_paragraph()

add_code_block(
    '// JwtInterceptor - 验证 Token'
)
add_code_block(
    '@Override'
)
add_code_block(
    'public boolean preHandle(HttpServletRequest req,'
)
add_code_block(
    '        HttpServletResponse resp, Object handler) {'
)
add_code_block(
    '    String auth = req.getHeader("Authorization");'
)
add_code_block(
    '    if (auth == null || !auth.startsWith("Bearer ")) return false;'
)
add_code_block(
    '    Claims claims = JwtUtil.parseToken(auth.substring(7));'
)
add_code_block(
    '    UserContext.setUserId(claims.get("userId", Integer.class));'
)
add_code_block(
    '    UserContext.setRole(claims.get("role", Integer.class));'
)
add_code_block(
    '    return true;'
)
add_code_block(
    '}'
)

doc.add_paragraph()
add_para(
    '密码安全：使用 BCryptPasswordEncoder 加密存储。BCrypt 自动加盐，'
    '相同密码每次加密结果不同，有效抵抗彩虹表攻击。用户默认密码为 123456。'
)

add_heading('5.2 成绩录入与提交', level=2)
add_para(
    '教师成绩录入采用"暂存"和"提交"两阶段设计：'
    '暂存（batchSave）允许教师分次录入、随时修改；'
    '提交（submitScore）将状态置为 1（已提交），提交后该学生成绩不可编辑。'
    '成绩计算公式：总评 = 平时成绩 × 30% + 考试成绩 × 70%，保留一位小数。'
)
add_code_block(
    '// 成绩计算逻辑'
)
add_code_block(
    'if (score.getUsualScore() != null && score.getExamScore() != null) {'
)
add_code_block(
    '    BigDecimal total = score.getUsualScore()'
)
add_code_block(
    '            .multiply(new BigDecimal("0.3"))'
)
add_code_block(
    '            .add(score.getExamScore()'
)
add_code_block(
    '                    .multiply(new BigDecimal("0.7")))'
)
add_code_block(
    '            .setScale(1, RoundingMode.HALF_UP);'
)
add_code_block(
    '    score.setTotalScore(total);'
)
add_code_block(
    '}'
)
add_code_block(
    'studentScoreService.saveOrUpdateBatch(scores);'
)
doc.add_paragraph()
add_para(
    '数据完整性保障：提交操作前自动调用 batchSave 持久化当前数据，'
    '防止提交时数据还在前端输入框而未被保存。'
    '另外，系统启动时 DataInitService 自动为已有学生生成缺失的成绩记录（幂等操作）。'
)
add_image('score_distribution.png', '图4 成绩分布统计示例图')

add_heading('5.3 成绩申诉处理', level=2)
add_para(
    '学生端填写申诉理由后 POST /appeal 提交（status=0，待处理），'
    '后端自动从 JWT 中获取 studentId。管理员端 GET /appeal/page 查看所有待处理的申诉，'
    '列表使用批量查询展示学生姓名、课程名称和成绩（避免 N+1）。'
    '管理员审核后 PUT /appeal/handle 设置 status（1通过/2驳回）和回复内容。'
)

add_code_block(
    '// 申诉列表批量关联查询（N+1 优化）'
)
add_code_block(
    'List<Integer> studentIds = records.stream()'
)
add_code_block(
    '        .map(ScoreAppeal::getStudentId).toList();'
)
add_code_block(
    'List<Integer> scoreIds = records.stream()'
)
add_code_block(
    '        .map(ScoreAppeal::getScoreId).toList();'
)
add_code_block(
    'Map<Integer, SysUser> userMap = sysUserService'
)
add_code_block(
    '        .listByIds(studentIds).stream()'
)
add_code_block(
    '        .collect(Collectors.toMap(SysUser::getId, Function.identity()));'
)
add_code_block(
    'Map<Integer, StudentScore> scoreMap = studentScoreService'
)
add_code_block(
    '        .listByIds(scoreIds).stream()'
)
add_code_block(
    '        .collect(Collectors.toMap(StudentScore::getId, Function.identity()));'
)

add_heading('5.4 数据初始化', level=2)
add_para(
    '系统设计了 DataInitService，在启动时通过 CommandLineRunner 自动执行数据补全：'
    '(1) fillMissingScores：遍历所有活跃学生，检查是否已有对应 teacher_course 的成绩记录，'
    '缺失则自动生成随机成绩（平时60-100，期末50-100）。'
    '(2) 管理员也可通过 POST /data/init 手动触发。'
    '该操作是幂等的，不会覆盖已有成绩。'
)

# ============================================================
# 六、系统测试
# ============================================================
add_heading('六、系统测试', level=1)
add_heading_line('')

add_para(
    '系统测试覆盖功能测试、异常测试和边界测试，部分测试用例及结果如下：'
)

headers = ['编号', '测试用例', '输入', '预期结果', '实际结果']
rows = [
    ['TC-01', '管理员登录', 'admin / 123456', '登录成功，返回token', '通过'],
    ['TC-02', '错误密码登录', 'admin / wrong', '返回400，提示账号或密码错误', '通过'],
    ['TC-03', '空参数登录', '{}', '返回400，提示请输入账号和密码', '通过'],
    ['TC-04', '无token访问接口', '不传Authorization', '返回401，提示未登录', '通过'],
    ['TC-05', '伪造token访问', 'Bearer fake...', '返回401，token无效', '通过'],
    ['TC-06', '创建重复用户名', '已存在的username', '返回400，提示数据重复', '通过'],
    ['TC-07', '删除被引用的数据', '删除有外键关联的记录', '返回400，提示已被引用', '通过'],
    ['TC-08', '负数页码', 'pageNum=-1', '默认返回第一页', '通过'],
    ['TC-09', '软删用户后查成绩', '删除用户→查成绩总览', '成绩仍存在，显示用户名', '通过'],
    ['TC-10', '软删后重建同用户名', '删除→同用户名新建', '恢复旧记录，保留成绩', '通过'],
    ['TC-11', '跨角色越权访问', '学生访问/admin/user', '重定向到学生首页', '通过'],
    ['TC-12', '成绩录入后提交', '录成绩→提交', 'status=1，不可编辑', '通过'],
]
add_table(doc, headers, rows, col_widths=[1.2, 3.5, 3.5, 4, 1.5])

# ============================================================
# 七、总结与展望
# ============================================================
add_heading('七、总结与展望', level=1)
add_heading_line('')

add_para(
    '本系统基于 Spring Boot 3 + Vue 3 前后端分离架构，实现了一个功能完整的高校成绩管理系统。'
    '涵盖用户管理、基础数据管理、授课管理、成绩录入/查询/统计、申诉处理等核心业务，'
    '支持管理员、教师、学生三种角色的协同操作。'
)
add_para(
    '在技术实现上，系统采用了 JWT 无状态认证保证安全性，'
    'BCrypt 加密保护密码，逻辑删除保障数据可恢复性，'
    '复合唯一索引解决软删除后的唯一约束冲突，'
    '批量查询优化避免 N+1 性能问题，'
    '全局异常处理防止信息泄露。'
    '前端采用 Vue 3 组合式 API + Element Plus 构建响应式界面，'
    'Pinia 管理状态，Axios 封装 HTTP 请求，实现了较好的用户体验。'
)
add_para(
    '未来可以从以下方面继续改进：(1) 引入单元测试和集成测试，提高代码质量；'
    '(2) 集成 Swagger/SpringDoc 自动生成接口文档；'
    '(3) 增加操作日志/审计功能，记录关键数据的变更历史；'
    '(4) 前端成绩录入增加自动保存草稿到 localStorage，防止意外关闭导致数据丢失；'
    '(5) 成绩大数据量时引入缓存（Redis）和异步处理（消息队列）。'
)

# ============================================================
# 参考文献
# ============================================================
add_heading('参考文献', level=1)
add_heading_line('')

refs = [
    '[1] 王福强. Spring Boot 实战. 北京：人民邮电出版社，2023.',
    '[2] 周志明. 深入理解 Java 虚拟机（第3版）. 北京：机械工业出版社，2019.',
    '[3] MyBatis-Plus 官方文档. https://baomidou.com/',
    '[4] Vue 3 官方文档. https://vuejs.org/',
    '[5] Element Plus 官方文档. https://element-plus.org/',
    '[6] JSON Web Token (RFC 7519). https://tools.ietf.org/html/rfc7519',
    '[7] Axios 官方文档. https://axios-http.com/',
    '[8] Pinia 官方文档. https://pinia.vuejs.org/',
]
for ref in refs:
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.space_after = Pt(3)
    r = p.add_run(ref)
    r.font.size = Pt(10)
    r.font.name = 'Microsoft YaHei'

# ============================================================
# Add page numbers
# ============================================================
add_page_number(doc)

# ============================================================
# Save
# ============================================================
doc.save(OUTPUT)
print(f'Report saved to: {OUTPUT}')
print(f'File size: {os.path.getsize(OUTPUT) / 1024:.1f} KB')
