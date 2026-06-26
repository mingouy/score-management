import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.font_manager as fm
import os

d = r'D:\score-management\report_images'
os.makedirs(d, exist_ok=True)

font_prop = None
for fp in fm.fontManager.ttflist:
    if any(k in fp.name.lower() for k in ['simhei', 'simsun', 'microsoft yahei', 'msyh', 'deng', 'fang', 'kai', 'song']):
        font_prop = fm.FontProperties(fname=fp.fname)
        break

fkw = {}
if font_prop:
    fkw['fontproperties'] = font_prop

def add_font(ax, **kw):
    if font_prop:
        kw['fontproperties'] = font_prop
    return kw

# ==================== 1. Architecture Diagram ====================
fig, ax = plt.subplots(figsize=(10, 6.5))
ax.set_xlim(0, 10)
ax.set_ylim(0, 6.5)
ax.axis('off')

layers = [
    (1.5, 5.0, 7, 1.0, '浏览器 (Vue 3 SPA)\nElement Plus UI / Axios HTTP', '#E3F2FD'),
    (1.5, 3.5, 7, 1.0, 'Vite 开发服务器 (端口 3000)\n代理 /api -> http://localhost:8080', '#FFF3E0'),
    (1.5, 2.0, 7, 1.0, 'Spring Boot 后端 (端口 8080)\nController -> Service -> Mapper', '#E8F5E9'),
    (1.5, 0.5, 7, 1.0, 'MySQL 数据库 (端口 3306)\nscore_management (10张表)', '#FCE4EC'),
]

for x, y, w, h, label, color in layers:
    ax.add_patch(plt.Rectangle((x, y), w, h, facecolor=color, edgecolor='#333', linewidth=1.5))
    ax.text(x + w/2, y + h/2, label, ha='center', va='center', fontsize=9, **fkw)

ax.set_title('图1 系统架构图', fontsize=14, pad=15, **fkw)
plt.tight_layout()
plt.savefig(os.path.join(d, 'architecture.png'), dpi=120, bbox_inches='tight')
plt.close()
print('1/4 Architecture diagram done')

# ==================== 2. ER Diagram ====================
fig, ax = plt.subplots(figsize=(12, 8))
ax.set_xlim(0, 12)
ax.set_ylim(0, 8)
ax.axis('off')

entities = [
    (4.0, 6.5, 2.0, 0.7, 'sys_user\n用户表', '#E3F2FD'),
    (1.5, 3.0, 2.0, 0.7, 'student_info\n学生信息表', '#FFF3E0'),
    (5.5, 4.5, 2.0, 0.7, 'course\n课程表', '#E8F5E9'),
    (8.5, 4.5, 2.0, 0.7, 'semester\n学期表', '#FCE4EC'),
    (3.5, 0.8, 2.2, 0.7, 'teacher_course\n授课表', '#F3E5F5'),
    (8.5, 3.0, 2.0, 0.7, 'clazz\n班级表', '#E0F2F1'),
    (8.5, 1.5, 2.0, 0.7, 'major\n专业表', '#F1F8E9'),
    (0.5, 0.3, 2.0, 0.7, 'student_score\n成绩表', '#E0F7FA'),
    (5.5, 0.3, 2.0, 0.7, 'score_appeal\n申诉表', '#FFF9C4'),
    (10.0, 5.5, 2.0, 0.7, 'college\n学院表', '#FFEBEE'),
]

for x, y, w, h, label, color in entities:
    ax.add_patch(plt.Rectangle((x, y), w, h, facecolor=color, edgecolor='#555', linewidth=1.2))
    ax.text(x + w/2, y + h/2, label, ha='center', va='center', fontsize=8, **fkw)

ax.set_title('图2 数据库E-R关系图', fontsize=14, pad=10, **fkw)
plt.tight_layout()
plt.savefig(os.path.join(d, 'er_diagram.png'), dpi=120, bbox_inches='tight')
plt.close()
print('2/4 ER diagram done')

# ==================== 3. Score Distribution ====================
labels = ['<60', '60-69', '70-79', '80-89', '>=90']
values = [8, 15, 28, 32, 17]
colors = ['#E74C3C', '#F39C12', '#3498DB', '#2ECC71', '#1ABC9C']

fig, ax = plt.subplots(figsize=(8, 5))
bars = ax.bar(labels, values, color=colors, edgecolor='white', linewidth=1.5)
for bar, v in zip(bars, values):
    ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.5, str(v), ha='center', fontsize=11, **fkw)

ax.set_xlabel('分数段', fontsize=11, **fkw)
ax.set_ylabel('人数', fontsize=11, **fkw)
ax.set_title('图3 成绩分布统计图', fontsize=14, pad=12, **fkw)
ax.set_ylim(0, max(values) + 8)
ax.spines['top'].set_visible(False)
ax.spines['right'].set_visible(False)
plt.tight_layout()
plt.savefig(os.path.join(d, 'score_distribution.png'), dpi=120, bbox_inches='tight')
plt.close()
print('3/4 Distribution chart done')

# ==================== 4. JWT Auth Flow ====================
fig, ax = plt.subplots(figsize=(10, 7))
ax.set_xlim(0, 10)
ax.set_ylim(0, 7)
ax.axis('off')

cols = [('前端 (Vue/Axios)', 0.5), ('后端 (Spring Boot)', 3.5), ('数据库 (MySQL)', 6.8)]
for label, x in cols:
    ax.text(x + 1.2, 6.5, label, ha='center', va='center', fontsize=10, fontweight='bold', **fkw)
    ax.axvline(x + 1.2, color='#ccc', linewidth=0.5, linestyle='--', alpha=0.5)

steps = [
    (0.5, 5.8, '1. POST /auth/login'), (3.5, 5.5, '2. 查询用户'),
    (3.5, 4.8, '3. BCrypt验证密码'),
    (3.5, 4.1, '4. JwtUtil.generateToken()'),
    (0.5, 4.1, '5. 返回{token,role,name}'),
    (0.5, 3.0, '6. 请求: Authorization\n   Bearer xxx'),
    (3.5, 3.0, '7. JwtInterceptor解析\n   设置UserContext'),
    (3.5, 2.2, '8. Controller/Service\n   执行业务逻辑'),
    (0.5, 1.5, '9. 返回JSON响应'),
    (3.5, 1.5, '10. 清理ThreadLocal'),
]

for x, y, text in steps:
    color_map = {0.5: '#E3F2FD', 3.5: '#E8F5E9', 6.8: '#FFF3E0'}
    c = color_map[x]
    ax.text(x + 1.2, y, text, ha='center', va='center', fontsize=7.5,
            bbox=dict(boxstyle='round,pad=0.3', facecolor=c, edgecolor='#999', linewidth=1))

# Arrows frontend <-> backend
for y in [5.5, 4.5, 4.1, 3.7, 3.4, 2.6, 1.9]:
    ax.annotate('', xy=(3.5, y), xytext=(1.7, y), arrowprops=dict(arrowstyle='->', lw=1, color='#3498DB'))
    if y < 3.5:
        ax.annotate('', xy=(1.7, y-0.1), xytext=(3.5, y-0.1), arrowprops=dict(arrowstyle='->', lw=1, color='#E74C3C'))
    else:
        ax.annotate('', xy=(1.7, y-0.4), xytext=(3.5, y-0.4), arrowprops=dict(arrowstyle='->', lw=1, color='#E74C3C'))

ax.set_title('图4 JWT认证流程图', fontsize=14, pad=15, **fkw)
plt.tight_layout()
plt.savefig(os.path.join(d, 'jwt_flow.png'), dpi=120, bbox_inches='tight')
plt.close()
print('4/4 JWT flow done')

print('\nAll images generated successfully in', d)
