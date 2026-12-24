# 摄影测量基础

<tag orange>更新中</tag>

## 课程概况

同济大学测绘专业基础课程，必修。大三上学期授课，3 学分。

教材：

- _Introduction to Modern Photogrammetry_ by Edward M. Mikhail, James S. Bethel, J. Chris McGlone, `ISBN 0-471-30924-9`
- 《摄影测量学》（第三版），潘励等编，武汉大学出版社，`ISBN 978-7-307-23548-9`
- 《摄影测量学》（第三版），王佩军、徐亚明编，武汉大学出版社，`ISBN 978-7-307-17773-4`

**考核形式：期末开卷考试**，只允许携带不超过 2 张 A4 纸的材料，可带计算器。计算与推导题范围不会超出书面作业范畴。

像片纠正与正射图部分只略微带过，考试不要求，主要由其他课程讲授，因此未作整理。

## 主要内容

```markmap
# 摄影测量
- 绪论
  - 摄影测量的定义、基本任务、特点、发展
  - 摄影测量产品
- 量测相机与航空摄影
  - 光学成像基础
  - 量测用相机的特点
  - 航空摄影资料要求
    - 飞行质量要求
    - 影像质量要求
- 基础知识
  - 中心投影原理
  - 特殊点、线
    - 投影中心、透视轴
    - 像主点、主横线
    - 像底点、主垂线
    - 等角点、等比线
    - 主垂面、主纵线、主遁点、主合点/线
  - 常见坐标系：像平面、像空间、像空间辅助、摄影测量坐标系
  - 视差与立体视觉
    - 投影差及相关公式
    - 摄影基线、基高比
    - 核点、核面、核线、同名核线
- 数学概念
  - 平面间八参数投影
  - 内方位元素、内定向
  - 外方位元素、外定向：线元素、角元素、转角系统
  - 共线条件方程式：物点、投影中心、像点三点共线
  - 共面条件方程式：同名光线与基线共面
- 后方-前方交会
  - 后方交会
    - 核心：地面控制点 → 外方位元素
    - 要求：至少 3 个不共线控制点
    - 基础：共线条件方程式
    - 迭代求解
  - 前方交会
    - 核心：内外方位元素 → 物方坐标
    - 基础：共线条件方程式
    - 建立与物方平行的像空辅助坐标系
    - 点投影系数计算法
- 相对-绝对定向
  - 相对定向
    - 核心：确定立体像对的相对关系
    - 要求：至少 5 对同名点，无需物方坐标
    - 基础：共面条件方程式
    - 单独像对相对定向
    - 连续像对相对定向
  - 绝对定向
    - 核心：自由立体模型变换到实际坐标系
    - 要求：至少 2 个平高点、1 个高程点不共线
    - 基础：三维空间相似变换
    - 迭代求解
- 解析空中三角测量
  - 系统误差改正：材料变形、物镜畸变、大气折光、地球曲率
  - 航带网法
    - 对单条航带平差，观测值为模型坐标
    - 数学模型：非线性多项式
    - 计算量小、无需初值，但精度低
  - 独立模型法
    - 对单元模型平差，观测值为模型坐标
    - 平差模型：空间三维相似变换
    - 计算量不大且精度较高
  - 光束法
    - 平差单元：光束（影像）
    - 观测值：像点坐标
    - 平差模型：共线方程式
    - 精度最高，但计算量大
  - 立体像对的光束法严密解（一次定向）
  - 精度评定
```

::: details 超星知识图谱

取自 [超星课程门户](https://mooc1.chaoxing.com/course-ans/courseportal/portal/4AQksQvkWJdGT07BAQGrGg==) 中的知识图谱。

```markmap
---
markmap:
  theme: cards
---

# 摄影测量基础
- Introduction to the fundamentals of photogrammetry  
  课程介绍
  - Main contents of the course  
    课程主要内容
  - Teaching materials  
    所用教材
  - International academic organizations  
    国内外学术组织
  - References, journals & related websites  
    参考书籍、期刊以及相关网站
- Introductory concepts  
  绪论
  - Definitions & the fundamental task  
    定义及基本任务
    - Definitions  
      定义
      - Traditional photogrammetry  
        传统摄影测量定义
      - Modern photogrammetry  
        现代摄影测量定义 ==[重点]==
    - The fundamental task  
      摄影测量的基本任务
      - Establish the geometric relationship between the image & the object  
        建立「影像与被摄物体间的几何关系」 ==[重点]==
      - Resolving the correspondence problem  
        解决「对应-同名点」问题 ==[重点]==
  - History  
    发展历史
    - Analog photogrammetry  
      模拟摄影测量 ==[重点]==
    - Analytical photogrammetry  
      解析摄影测量 ==[重点]==
    - Digital photogrammetry  
      数字摄影测量 ==[重点]==
  - Photogrammetric system  
    摄影测量系统
    - Acquisition & preparation of imagery & support data  
      影像与辅助数据的获取与预处理
      - Acquisition & preparation of imagery  
        影像获取与预处理
        - Aerial frame photography  
          框幅式航空摄影 ==[重点]==
        - Pushbroom imaging  
          线阵推扫式成像
      - Collection of supporting data  
        辅助数据获取
    - Photogrammetric processing  
      摄影测量处理 ==[重点]==
  - Photogrammetric applications & products  
    摄影测量的应用及产品
    - Photogrammetric applications  
      摄影测量应用
    - Products  
      产品 ==[重点]==
      - Image products  
        图像产品
      - Point & vector products  
        点和矢量形式产品
  - Sources of photogrammetric information  
    摄影测量信息的来源
- Photogrammetric sensing systems  
  摄影测量传感系统
  - The physics of remote sensing — electromagnetic energy  
    遥感物理学——电磁能
    - Radiometry — quantifying electromagnetic energy  
      辐射测量学——电磁能的量化
    - The electromagnetic spectrum  
      电磁波谱
  - Optics  
    光学
    - Refraction  
      折射
    - Imaging with a thin lens  
      薄透镜成像
    - Imaging with a thick lens  
      厚透镜成像
    - Aperture  
      孔径 / 光圈
    - Field of view  
      视场角
    - Illumination  
      照度
    - Lens aberrations  
      镜头像差
    - Lens distortion  
      物镜畸变 ==[重点]==
    - Depth of field & depth of focus  
      景深与焦深
    - Lens design  
      镜头设计
    - Reflective optical systems  
      反射光学系统
    - Dispersive optical elements  
      色散光学元件
  - Sensing  
    传感
    - Photographic film  
      摄影胶片
    - Sensitometry  
      感光度测定
    - Electro-optical sensors  
      光电传感器
  - Image quality & its evaluation  
    影像质量和影像质量评定
    - Resolution  
      分辨率
    - Quality requirements for aerial photography  
      航空摄影的质量要求
      - Flight requirements for aerial photography  
        空中摄影飞行质量的要求 ==[重点]==
      - Image quality inspection  
        影像质量检查 ==[重点]==
  - Imaging geometries  
    成像几何模式
    - Point sensors  
      点传感器
    - Line geometry  
      线阵几何
    - Area (frame) imaging geometry  
      面阵（框幅式）成像几何 ==[重点]==
  - Image motion compensation  
    像移补偿 ==[重点]==
  - Construction of a frame mapping camera  
    框幅式测绘相机的构造
    - Lens  
      镜头
    - Shutter  
      快门 ==[重点]==
    - Film magazine  
      胶片暗盒
    - Body  
      机身
    - Camera control  
      相机控制 ==[重点]==
    - Camera mount  
      相机支架
  - Camera calibration  
    相机校准
    - Geometric calibration  
      几何校准
    - Radiometric & spectral calibration  
      辐射与光谱校准
  - Active sensors  
    主动式传感器
  - Platforms for photogrammetric sensing systems  
     摄影测量传感系统的平台
    - Unmanned platforms  
      无人平台
    - Aircraft for aerial photography  
      航空摄影飞机
    - Satellite imaging platforms  
      卫星成像平台
- Elementary photogrammetry  
  摄影测量基本概念
  - Elementary perspective projection  
    中心投影基本概念
    - The concept of pinhole camera imaging  
      针孔相机成像原理 ==[重点]==
    - Perspective projection  
      透视投影 ==[重点]==
    - The difference between the vertical frame photograph & map  
      正直摄影航片与地形图的不同 ==[重点]==
    - Scale & coverage  
      比例尺与覆盖范围 ==[重点]==
  - Geometric properties of a single photograph  
    单张像片的解析
    - Special points, lines & planes on a single aerial photograph  
      单张航摄像片上的特殊点、线、面
      - Image plane & datum (object plane)  
        像片面以及基准面（物方面）==[重点]==
      - Perspective center  
        投影中心 ==[重点]==
      - Principal distance  
        主距 ==[重点]==
      - Flying height  
        航高 ==[重点]==
      - Principal point & its corresponding point  
        像主点及对应物点 ==[重点]==
      - Image nadir point & ground nadir point  
        像底点及地底点 ==[重点]==
      - Lsocenter  
        等角点 ==[重点]==
      - Principal vertical plane (plumb plane)  
        主垂面 ==[重点]==
      - principal line, vanishing line, principal horizontal line  
        主纵线、合线、主横线 ==[重点]==
      - Vanishing points  
        灭点（合点）==[重点]==
    - Image displacement  
      像点位移
      - Relief displacement  
        投影差 ==[重点]==
      - Displacement due to tilt  
        像片倾斜引起的像点位移 ==[重点]==
  - Coordinate reference frames in photogrammetry  
    摄影测量常用坐标系统
    - Image coordinate system  
      像方坐标系统
      - Pixel coordinate system (screen display coordinate systems)  
        像素坐标系（屏幕显示坐标系）
      - Fiducial marks & fiducial center  
        框标及框标中心 ==[重点]==
      - Image plane coordinate system  
        像平面坐标系 ==[重点]==
      - Image space coordinate system  
        像空间坐标系 ==[重点]==
      - Auxiliary image space coordinate system  
        像空间辅助坐标系 ==[重点]==
    - Object coordinate system  
      物方坐标系统
      - Object space coordinate system  
        地面摄影测量坐标系（地面参考坐标系）==[重点]==
      - Terrestial coordinate system  
        地面坐标系统 ==[重点]==
  - Geometric fundamentals of a stereopair  
    双像（立体像对）的解析
    - Stereo pair  
      立体像对 ==[重点]==
    - Parallax  
      视差 ==[重点]==
    - Stereo  
      立体视觉 ==[重点]==
    - Image overlap  
      影像的重叠
      - Forward overlap  
        航向重叠 ==[重点]==
      - Side overlap  
        旁向重叠 ==[重点]==
    - Epipolar geometry  
      核面几何
      - Epipolar planes  
        核面 ==[重点]==
      - Epipolar lines & correspondence epipolar lines  
        核线与同名核线 ==[重点]==
- Mathematical concepts & applications in photogrammetry  
  摄影测量中的数学概念及应用
  - Fundamentals of perspective geometry  
    透视几何基础
    - Perspective projection of lines: cross ratio  
      直线透视投影：交比不变性
    - Perspective projection of lines: three-parameter transformation  
      直线透视投影：三参数变换
    - Perspective projection of planes: two-dimensional invariance  
      平面透视投影：二维不变性
    - Perspective projection of planes: eight-parameter transformation  
      平面透视投影：八参数变换  ==[重点]==
    - Perspective projection between three-dimensional space and a plane  
      三维空间与平面间的透视投影 ==[重点]==
  - Sensor model & interior orientation  
    传感器模型与内定向
    - Interior orientation parameters  
      内方位元素 ==[重点]==
    - Interior orientation  
      内定向 ==[重点]==
  - Platform model & exterior orientation parameters  
    平台模型和外方位元素 ==[重点]==
  - Rotation matrix & direction cosines  
    旋转矩阵与方向余弦 ==[重点]==
  - Analytical computation for a single photograph  
    单张像片的解析计算
    - Formulation of collinearity condition for single-image photogrammetry  
      单像摄影过程共线性的表达
      - The collinearity equations  
        共线条件方程式 ==[重点]==
      - The plane projectivity equation as a form of the collinearity equations  
        平面投影变换方程——共线条件方程的一种特例 ==[重点]==
      - Line-based collinearity condition  
        线特征的共线条件方程
    - Space resection  
      空间后方交会 ==[重点]==
    - Single-ray backprojection  
      单射线反投影（基于单条射线的目标定位）==[重点]==
  - Analytical computation for a stereopair  
    立体像对的解析计算
    - The coplanarity equation  
      共面条件方程式 ==[重点]==
    - Relative orientation parameters & absolute orientation parameters  
      相对定向元素与绝对定向元素 ==[重点]==
    - Relative orientation  
      相对定向
      - Dependent (successive) relative orientation  
        连续像对的相对定向 ==[重点]==
      - Independent relative orientation  
        单独像对的相对定向 ==[重点]==
    - Space intersection  
      空间前方交会 ==[重点]==
    - Absolute orientation  
      绝对定向 ==[重点]==
    - Determining conjugate epipolar line equations  
      同名核线方程确定 ==[重点]==
    - Alternative forms of the collinearity & coplanarity equations  
      共线及共面条件方程的其它形式
    - The scale restraint equation  
      比例尺约束方程
    - Further consideration of ihe orientation parameters  
      方位元素的进一步考量
  - Analytical computation with stereo images  
    双像的解析计算
    - Space resection-space intersection method  
      空间后方交会-前方交会法 ==[重点]==
    - Relative orientation-absolute orientation method  
      相对定向-绝对定向法 ==[重点]==
- Triangulation  
  解析三角测量
  - Introduction of triangulation  
    解析三角测量概述 ==[重点]==
  - Image coordinate refinement  
    像点坐标精化（像点系统误差改正）
    - Comparator or scanner calibration  
      坐标量测仪或扫描仪校准
    - Film & platen deformations  
      胶片与压平板变形
    - Principal point displacement  
      主点位移 ==[重点]==
    - Lens distortion correction  
      物镜畸变校正 ==[重点]==
    - Atmospheric refraction  
      大气折光 ==[重点]==
    - Curvature of the earth  
      地球曲率 ==[重点]==
  - Block triangulation  
    区域网空中三角测量
    - Polynomial strip & block adjustment  
      多项式航带法区域网平差 ==[重点]==
    - Block adjustment by independent models  
      独立模型法区域网平差 ==[重点]==
    - Bundle block adjustment  
      光束法区域网平差
      - Principles of bundle adjustment  
        光束法平差原理 ==[重点]==
      - Computational procedure of bundle adjustment  
        光束法平差的解算流程 ==[重点]==
      - Bundle adjustment for a stereopair (simultaneous orientation method)    
        双像的光束法解算（一步定向法）==[重点]==
    - Evaluation of the block adjustment  
      区域网平差结果评估
      - Methods for evaluating the results of block adjustment  
        区域网平差质量评价方法
        - Block adjustment planning by simulation  
          基于模拟仿真的区域网平差方案设计 ==[重点]==
        - Qualitative evaluation  
          定性评估 ==[重点]==
        - Statistical evaluation  
          统计评估 ==[重点]==
      - Accuracy distribution pattern of block adjustment results  
        区域网平差精度分布规律 ==[重点]==
      - Principles for control point distribution in analytical aerotriangulation  
        区域网平差控制点布设原则 ==[重点]==
    - Block adjustment with added parameters (self-calibration)  
      带附加参数的区域网平差（自检校）==[重点]==
    - Integrated adjustment of photogrammetric & non-photogrammetric observations  
      摄影测量与非摄影测量观测值的联合平差 ==[重点]==
    - Utilization of navigational data  
      导航数据的应用
      - GPS-supported aerotriangulation  
        GPS 辅助空中三角测量 ==[重点]==
      - POS-supported aerotriangulation  
        POS 辅助空中三角测量 ==[重点]==
    - Numerical aspects of bundle adjustment  
      光束法平差的数值处理问题
      - Normal equation formation  
        法方程式构建 ==[重点]==
      - Normal equation reduction & solution  
        法方程式改化与求解 ==[重点]==
      - Normal equation formation with self-calibration parameters and/or constraint equations  
        带自检校参数或约束条件的法方程式构建
      - Solution algorithms  
        求解算法
      - Back-substitution  
        回代
      - Error propagation  
        误差传播
- Image correction & orthophoto  
  影像纠正与正射像片
  - Aerial photograph correction  
    航空影像的纠正
  - Optical differential correction  
    光学微分纠正
  - Production of orthophoto maps  
    正射影像图生产
- Photogrammetric instruments  
  摄影测量仪器
  - Introductions of photogrammetric instruments  
    摄影测量仪器概述
  - Hardcopy-based instruments  
    基于硬拷贝的仪器（模拟仪器）
    - Monocomparator  
      单像坐标量测仪
    - Stereocomparator  
      立体坐标量测仪
    - Point marker  
      激光刺点转点仪
    - Rectifier  
      纠正仪
    - Stereoplotter  
      立体测图仪
    - Scanner  
      扫描仪
  - Softcopy-based systems  
    基于软拷贝的系统
    - Single image environment  
      单片处理
    - Stereo environment  
      立体像对的处理
    - General photogrammetric workstation capabilities  
      摄影测量工作站应具有的一般功能 ==[重点]==
- Photogrammetric products  
  摄影测量产品
  - Hardcopy photogrammetric products  
    硬拷贝摄影测量产品
  - Digital photogrammetric products  
    数字摄影测量产品
  - Geographic information systems  
    地理信息系统
  - Three-dimensional products  
    三维产品
  - Product accuracy  
    产品精度
```

:::

## 致谢与额外说明

笔记内容参考了 [叶勤](https://celiang.tongji.edu.cn/info/1301/2418.htm) 老师的课件，并且大量参考了学长留下的两张纸材料（PDF 作者信息为 `ziqian liao` 与 `汤焱`）。在此表示感谢！

往年材料中有书面作业的题目与答案整理，但由此造就了大面积作业照搬照抄往年的情况，表述不清晰、不严谨的角落被无限放大。且每年的作业题会有细微变化，因此恕不再整理完整的作业题与答案。不过部分题目可能以例题形式进入正文。
