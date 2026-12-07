# 简易人脸识别系统（simple-face）

单进程 Django 应用，五个页面 + 一条识别主线：

```
登录 → 人脸识别页 → 打开摄像头 → 抓拍 → 后台 1:N 比对 → 显示结果 → 写入记录
```

| 页面 | 地址 | 作用 |
| --- | --- | --- |
| 登录页 | `/login/` | 用户名 + 密码，未登录禁止访问业务页 |
| 人脸识别页 | `/recognize/` | 打开摄像头、抓拍、识别、展示结果 |
| 人员管理页 | `/persons/` | 人员增删改查 + 人脸录入/删除 |
| 识别记录页 | `/records/` | 每次识别的照片、人员、距离、结果 |
| 统计看板 | `/dashboard/` | 今日成功/失败/成功率 + 两张图表 |

## 一、运行环境（本机已装好）

| 组件 | 实际版本 | 说明 |
| --- | --- | --- |
| Python | 3.10.20（miniconda `my310` 环境派生） | 工程内 `venv\` 已就绪 |
| Django | 4.2.16 | — |
| MySQL | 9.3.0（本机 `MySQL93` 服务） | 库名 `simple_face`，已建表并初始化数据 |
| dlib-bin | 19.24.6 | Windows 预编译轮子，免编译 |
| face_recognition | 1.3.0 | 128 维特征 |
| OpenCV | 4.10.0.84 | 摄像头自检、备用图像处理 |
| Bootstrap / ECharts | 5.3.3 / 5.5.1 | 已本地化到 `faceapp/static/vendor/`，断网可用 |

## 二、启动

**方式一（推荐）**：双击项目根目录的 `启动系统.bat`，随后浏览器访问
<http://127.0.0.1:8000/recognize/>。

**方式二**：命令行

```powershell
cd "C:\Users\Administrator\Doubao\chats\2026-12-06\new-chat\软件界面开发\simple-face"
.\venv\Scripts\python.exe manage.py runserver 127.0.0.1:8000
```

**账号**

| 账号 | 密码 | 权限 |
| --- | --- | --- |
| `第五个季节` | `9178666` | 超级管理员：业务页面 + `/admin/` 后台 |
| `demo` | `demo123456` | 普通演示账号，只能进业务页面 |

> 超级管理员由 `scripts/init_data.py` 维护（`SUPERUSER_NAME` / `SUPERUSER_PASSWORD`）。
> 旧版的 `admin / admin123456` 已被改名为 `第五个季节`，历史识别记录里的操作人不会断链；
> 想换账号名或密码，改脚本里这两个常量再执行 `python scripts/init_data.py` 即可。

数据库连接走环境变量，默认值已匹配本机（`DB_NAME=simple_face`、`DB_USER=root`、
`DB_PASSWORD=zhouyi20060704`、`127.0.0.1:3306`）。换机器时这样覆盖：

```powershell
$env:DB_PASSWORD="你的密码"; .\venv\Scripts\python.exe manage.py runserver
```

阈值同样支持环境变量覆盖：

| 参数 | 默认值 | 作用 |
| --- | --- | --- |
| `FACE_MATCH_THRESHOLD` | 0.48 | 小于它且领先第二名才算识别成功 |
| `FACE_LOW_THRESHOLD` | 0.58 | 小于它提示"相似度偏低"，再远就是不认识 |
| `FACE_MIN_GAP` | 0.06 | 第一名要领先第二个人多少，防止长相相近的同事被认混 |
| `FACE_MIN_SIZE` | 80 | 录入时人脸短边下限 |
| `FACE_RECOGNIZE_MIN_SIZE` | 55 | 识别时人脸短边下限（站远一点也认） |
| `FACE_MAX_TEMPLATES` | 3 | 每人最多存几张模板 |
| `FACE_SAME_TEMPLATE_THRESHOLD` | 0.20 | 和自己已有模板太像就只刷新，不重复存 |
| `FACE_DUPLICATE_THRESHOLD` | 0.55 | 录入查重，撞到别人就拒绝 |
| `FACE_MAX_UPLOAD_MB` | 5 | 上传图片大小上限 |

## 三、演示照片（photos/）

都是 AI 合成的虚构人像，人脸库当前是空的，随便挑一张录进去就能跑通成功分支：

| 文件 | 用途 | 预期 |
| --- | --- | --- |
| `P001.jpg` | 可录入给任意人员的底库照片（如 P001 王俊杰） | — |
| `P001_2.jpg` | 与 `P001.jpg` 同一人的另一张（两张距离 0.2141） | 录入 P001.jpg 后用它识别 → 识别成功 |
| `stranger.jpg` | 未登记人员（与底库距离 0.9349） | 数据库中未查询到该人员 |
| `scenery.jpg` | 无人物风景照 | 未检测到人脸，请正对摄像头 |
| `two_people.jpg` | 两人同框 | 检测到多张人脸，请保证画面中只有一人 |
| `too_small.jpg` | 人脸被缩到约 70px | 人脸过小，请靠近摄像头 |
| `far_away.jpg` | 远景全身 | 未检测到人脸（人脸太小，HOG 直接检不到） |
| `P002.jpg` | 第二名演示人像 | 可录入给任意人员 |

录入人脸有三种方式：人员管理页点"上传照片"选本地图片、点"摄像头录入"现场拍一张、
`python scripts/load_face.py P001 photos/P001.jpg`，或直接上传到 `/admin/face_feature/`。

**录入会查重：一个人脸只能对应一个人员。** 新录入的人脸会先跟底库里其他人的特征比一遍，
距离 ≤ `FACE_DUPLICATE_THRESHOLD`（默认 0.55）就判定为同一张脸，直接拒绝并提示已经属于谁，
例如"这张人脸已经录入为「吴彦祖」（编号 P002）…请先删除 P002 的人脸再录入"。
同一个人重录自己的脸不受影响（比对时排除本人），会覆盖旧特征。
随时可用 `scripts/check_duplicate.py` 把底库两两比一遍，确认没有一张脸挂在两个名字下。

## 四、命令行自检脚本

```powershell
.\venv\Scripts\python.exe scripts\check_face.py photos\P001.jpg photos\P001_2.jpg   # 单图检测 + 两人脸距离
.\venv\Scripts\python.exe scripts\load_face.py P001 photos\P001.jpg                 # 命令行录入人脸
.\venv\Scripts\python.exe scripts\verify_match.py photos\P001_2.jpg                 # 命令行验证 1:N 比对
.\venv\Scripts\python.exe scripts\check_duplicate.py                                # 底库查重（同一张脸是否绑了两个人）
.\venv\Scripts\python.exe scripts\reencode_templates.py                             # 换了检测参数后重算底库特征
.\venv\Scripts\python.exe scripts\init_data.py                                      # 重建账号与 4 名人员
.\venv\Scripts\python.exe scripts\threshold_sweep.py                                # 阈值实验（需先备 experiments 照片）
```

## 五、本次实测结果

当前底库：`P001 王俊杰`、`P002 吴彦祖` 各一条 128 维特征（照片分别取自本人，两人特征距离 0.6066）。

| 用例 | 返回 result | 距离 | 页面提示 |
| --- | --- | --- | --- |
| 吴彦祖的照片 | `success` | 0.0000 | 识别成功 + 吴彦祖 / P002 / 技术部 |
| 王俊杰的照片 | `success` | 0.0000 | 识别成功 + 王俊杰 / P001 / 市场部 |
| stranger.jpg | `unmatched` | 0.9326 | 数据库中未查询到该人员 |
| scenery.jpg | `no_face` | — | 未检测到人脸，请正对摄像头 |
| two_people.jpg | `multi_face` | — | 检测到多张人脸，请保证画面中只有一人 |
| too_small.jpg | `too_small` | — | 人脸过小，请靠近摄像头 |
| 阈值压到 0.10 时识别底库照片 | `low` | — | 相似度偏低，请调整姿态后重试 |

其他已验证项：登录拦截（未登录访问 `/recognize/` 返回 302 到 `/login/?next=...`）、五个页面 200、
人员增删改查与编号重复校验、人脸录入/删除、记录分页与结果筛选、统计四项指标与六类分布、
近 7 天柱状图接口、Excel 导出（中文不乱码，7 行 = 表头 + 6 条记录）、多帧识别接口、
本机摄像头可被打开（OpenCV 读到 640×480 画面）。

## 六、摄像头打不开时按顺序排查

1. **必须通过 `http://127.0.0.1:8000` 或 `http://localhost:8000` 访问**，直接双击 HTML 文件（`file://`）不行。
2. 第一次点击"打开摄像头"浏览器会弹权限框，选"允许"；误点拒绝后，点地址栏左侧的摄像头图标改回允许。
3. 腾讯会议、QQ 视频、钉钉等占用摄像头时会报 `NotReadableError`，关掉这些程序再试。
4. 用 Chrome / Edge / Firefox 新版；IE 与部分国产双核浏览器兼容模式不支持 `getUserMedia`。
5. 换端口或换机器访问时，`ALLOWED_HOSTS` 里需要补上主机名。

## 七、目录结构

```
simple-face/
├── manage.py
├── 启动系统.bat
├── requirements.txt
├── simpleface/                  # 配置：settings.py、urls.py、wsgi.py
├── faceapp/
│   ├── models.py                # Person / FaceFeature / RecognizeLog
│   ├── admin.py
│   ├── urls.py
│   ├── views/                   # pages.py / person.py / face.py / record.py / stats.py
│   ├── utils/                   # response.py / face.py / dlib_bootstrap.py
│   ├── templates/               # base + 五个页面
│   └── static/                  # css、js（common/camera/persons/face/records/dashboard）、vendor
├── scripts/                     # init_data / check_face / load_face / verify_match / check_duplicate / threshold_sweep
├── photos/                      # 演示照片
├── media/                       # 运行时的人脸照与抓拍图
└── experiments/{known,unknown}  # 阈值实验样本目录（S3）
```

## 八、与文档不一致或额外加固的四处实现细节

1. **`faceapp/utils/dlib_bootstrap.py`（新增文件）**：dlib 在 Windows 上打不开含中文的路径，
   本工程目录名是"软件界面开发"，直接跑会报 `RuntimeError: Unable to open ...dat`。
   该模块在导入 `face_recognition` 前，把 4 个模型文件复制到 `%LOCALAPPDATA%\simple-face-models`
   再加载，接口与调用方式完全不变。放到纯英文目录下运行也不会受影响。
2. **多尺度人脸检测**：`utils/face.py` 的 `_detect()` 按 800 → 1280 → 480(上采样) → 320(上采样) → 1280(上采样)
   逐级试，命中即返回。HOG 检测器对"脸占画面绝大部分"的特写和几十像素的小脸都不敏感，
   固定 800px 会让自拍特写误报"未检测到人脸"（实测一张 1280×1707 的自拍只有缩到 480 再上采样才检得到），
   而只认大尺度又会漏掉站得远的人。多尺度回退之后，特写、日常距离、一两米外都能检，
   其余判定逻辑（多脸、过小、阈值）完全不变。
3. **MySQL 版本**：本机装的是 MySQL 9.3（文档写 8.0），`mysqlclient` 与 `JSONField` 行为一致，
   `Person / FaceFeature / RecognizeLog` 三张表、utf8mb4 字符集均按文档建好。
4. **录入查重（文档没写，但必须做）**：文档只要求"检测到一张脸就存特征"，照做会出现同一张脸
   被录给两个人员的情况——底库里有两份几乎相同的特征，识别时只能随机落到其中一个名字上。
   现在 `views/face.py` 录入前先调 `utils/face.py::check_duplicate()` 与底库其他人比一遍，
   距离 ≤ `FACE_DUPLICATE_THRESHOLD`（默认 0.55）就拒绝入库；`models.FaceFeature.clean()`
   里也加了同一道判断，走 Django Admin 直接加特征同样拦得住。上传照片和摄像头拍照两条路径
   都打同一个 `/api/face/register/` 接口，所以两种录入方式都受这条规则约束。
5. **一人多模板 + 领先幅度判定（为提升实际识别率）**：原来一人只留一张特征，换个角度、换种光线
   距离就掉到 0.5 以上，站到镜头前常常认不出。现在每人最多存 `FACE_MAX_TEMPLATES`（默认 3）张模板，
   录入时若和已有模板距离 < 0.20 视为同一角度，只刷新不占坑；识别时按"每人取最小距离"参与排序，
   只要有一张模板对得上就算对得上。判定还加了领先幅度：第一名要比第二个人至少近 `FACE_MIN_GAP`（0.06）
   才算成功，否则降级为"相似度偏低"，避免两个长相接近的同事被认混。
   换过检测尺度后底库特征可用 `scripts/reencode_templates.py` 统一重算，保证和现场拍摄同一基准。

另外人员管理页在"上传照片"之外补了**摄像头录入**：同一行点"摄像头录入"弹窗开摄像头，
拍照后走同一个 `/api/face/register/` 接口入库，录完自动释放摄像头。

## 九、选做任务完成情况

- **S1 多帧识别**：`/api/recognize_multi/`，识别页"识别模式"选"多帧识别（连拍 3 帧）"，按人员投票 + 最小距离取帧。
- **S2 连续识别**：识别页"连续识别：开"按钮，每 2 秒抓拍一次，同一人 10 秒内只记一条。
- **S3 阈值实验**：`scripts/threshold_sweep.py`，样本放 `experiments/known`、`experiments/unknown`。
- **S4 导出 Excel**：记录页右上角"导出 Excel"，`/api/records/export/`，最多 1000 条。