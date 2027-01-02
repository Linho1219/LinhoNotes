# 18 GPS 网的观测与平差

> [!caution]
>
> 整理中，本页含未经人类审编的 AIGC 初稿。

假设上午、下午各测了一次从 $C$ 到 $D$ 的 [基线向量](./17-边角网与导线网#从平面控制网到-gps-网)。将两次所得的 $\Delta X,\Delta Y,\Delta Z$ 分别相减，如果都接近零，说明两次测量的结果相符。若两次都没直接解算 $CD$ 这条基线，还能不能作同样的检核？

## 独立基线与异步环

GPS 测量不要求相邻控制点互相通视，选点时主要考虑能否良好地接收卫星信号。组成控制网时，不要求三角形的角度接近 $60^\circ$，宜优先联测相邻点、短边和与已知点相连的边。

沿用 [第 15 节](./15-我国的大地坐标系#_2000-国家-gps-大地控制网的整体平差) 的例子。4 台接收机第一时段在 $A,B,C,D$，第二时段在 $C,D,E,F$。每个时段能组成 $6$ 条基线，从中选出 $3$ 条，要求连通这 $4$ 个点且自身不构成闭合环。

![两时段中独立基线的两种选法，左图重复观测 CD，右图分别经 B 和 E 推算 CD](./images/gps-loop.svg)

- 左图，两次都选了 $CD$，称为**重复边**，直接比较 $\boldsymbol b_{CD}^{(1)}$ 和 $\boldsymbol b_{CD}^{(2)}$。
- 右图，第一次经 $B$ 推得 $\boldsymbol b_{CD}^{(1)}=\boldsymbol b_{BD}-\boldsymbol b_{BC}$，第二次经 $E$ 推得 $\boldsymbol b_{CD}^{(2)}=\boldsymbol b_{CE}+\boldsymbol b_{ED}$。用第二次推算的结果减去第一次，就是沿 $B\to C\to E\to D\to B$ 绕行一周的**异步环闭合差**。

$$
\boldsymbol w=\boldsymbol b_{CD}^{(2)}-\boldsymbol b_{CD}^{(1)}
=\boldsymbol b_{BC}+\boldsymbol b_{CE}+\boldsymbol b_{ED}-\boldsymbol b_{BD}
$$

因此，**重复边可以看成只有两条边的异步环**。转一圈时，凡是绕行方向与基线方向相反的，三个分量都要变号。

设各时段选出的独立基线共 $m$ 条，连成一张有 $n$ 个点的网。连通全网只需要 $n-1$ 条基线，再增加一条就多一个独立闭合环。每个环有 $X,Y,Z$ 三个坐标条件，故纯 GPS 网的独立异步环数 $t$ 和多余观测数 $r$ 为

$$
\boxed{t=m-n+1,\qquad r=3(m-n+1)}
$$

上图两种选法都是 $m=6,n=6$，只有 $1$ 个独立异步环、$3$ 个多余观测。把两种选法所得的闭合差都算出来，也不能当作两个独立的检核条件。

## 平差前的质量检核

将 $\boldsymbol w$ 的三个分量分别记为 $w_X,w_Y,w_Z$，全长闭合差为

$$
w=\sqrt{w_X^2+w_Y^2+w_Z^2}
$$

设环内有 $k$ 条边，先近似认为各条基线互不相关，且每条基线的三个坐标分量与基线长度等精度。若第 $i$ 条边的中误差为 $\sigma_i$，则按三倍中误差取异步环的**分量限差**

$$
\Delta_X=\Delta_Y=\Delta_Z=3\sqrt{\sigma_1^2+\cdots+\sigma_k^2}
$$

取各边中误差均为 $\sigma$，分量限差就变成了 $3\sqrt{k}\sigma$。再将三个分量限差平方和开方，得**全长限差** $3\sqrt{3k}\sigma$。

| 检核对象 | 分量限差 | 全长限差 |
| --- | --- | --- |
| 异步环 | $3\sqrt{k}\sigma$ | $3\sqrt{3k}\sigma$ |
| 重复边，取两倍中误差 | $2\sqrt{2}\sigma$ | $2\sqrt{6}\sigma$ |
| 同步环，单基线解 | $\dfrac15\sqrt{k}\sigma$ | $\dfrac15\sqrt{3k}\sigma$ |

同步环中，如果每条基线都由同一组坐标相减求得，闭合差必为零。各条基线分别解算时，实际采用的数据可能稍有不同，闭合差应很小。表中按课件第 11 页的公式和教材式（5-4-61）取同步环限差。这里的 $1/5$ 乘的是 $\sqrt{k}\sigma$。若照课件文字将异步环的分量限差再除以 $5$，得到的结果会是表中数值的 $3$ 倍。

> [!note]
>
> 接收机标称精度可按 $\sigma_i=a+bD_i$ 计算。课件估算全环精度时还给出了另一种取法 $\sigma=\sqrt{a^2+(b\bar D)^2}$，其中 $\bar D$ 为平均边长。两式数值不同，计算时按题给的精度公式取值。

**例**　右图四边环平均边长为 $4\operatorname{km}$，设 $a=3\operatorname{mm}$，$b=1\times10^{-6}$，按平方和开方估算。因 $b\bar D=4\operatorname{mm}$，故 $\sigma=5\operatorname{mm}$，得

$$
\Delta_X=\Delta_Y=\Delta_Z=30\operatorname{mm},\qquad
\Delta=30\sqrt3\operatorname{mm}\approx52\operatorname{mm}
$$

若闭合差为 $(16,-8,4)\operatorname{mm}$，则 $w\approx18.3\operatorname{mm}$，各项均合格。若换成 $(32,-8,4)\operatorname{mm}$，虽然 $w\approx33.2\operatorname{mm}$ 仍小于全长限差，但 $X$ 分量已超限，应先查明原因。

还有一类误差用闭合差很难发现。例如右图第一时段 $B$ 点天线对中有误，$\boldsymbol b_{BC}$ 和 $\boldsymbol b_{BD}$ 的起点就一起偏了。两者一减，影响恰好抵消。因此即使异步环闭合，也不能保证 $B$ 点的位置正确。对观测条件较差的点，宜在不同时段重复设站。

## 三维独立网平差

GPS 采用 **WGS84** 地心坐标系。它以地球质心为原点，初始定向按 BIH 1984.0 的定义，$Z$ 轴指向协议地球极，$X$ 轴指向零度子午面和赤道面在零经度处的交线方向，$Y$ 轴按右手法则确定。

在同一空间直角坐标系中平差，可以直接用基线向量作观测值，无须像 [边角网](./17-边角网与导线网#平差前观测值的归算) 那样先归算到高斯平面。

设 $\boldsymbol X_i^0$ 为 $i$ 点的近似坐标，$\delta\boldsymbol X_i$ 为坐标改正数。平差后，基线向量应等于终点坐标减起点坐标，即

$$
\boldsymbol b_{ij}+\boldsymbol v_{ij}
=(\boldsymbol X_j^0+\delta\boldsymbol X_j)-(\boldsymbol X_i^0+\delta\boldsymbol X_i)
$$

记 $\boldsymbol l_{ij}=\boldsymbol b_{ij}-(\boldsymbol X_j^0-\boldsymbol X_i^0)$，得

$$
\boldsymbol v_{ij}=\delta\boldsymbol X_j-\delta\boldsymbol X_i-\boldsymbol l_{ij}
$$

这个式子本来就是线性的。每条基线对应三行误差方程，在起点、终点对应的三列分别填 $-\boldsymbol I_3,\boldsymbol I_3$，其余填零。全网合写为

$$
\boldsymbol V=\boldsymbol A\delta\boldsymbol X-\boldsymbol l
$$

> [!important]
>
> 将网中各点同时平移任意一个向量，所有的坐标差都不变。若将网旋转或缩放，坐标差就变了。可见基线向量已经给出了**定向和尺度**，只缺三个平移量。因此连通的 GPS 网秩亏数为 $3$，固定一个点的三维坐标即可。

将固定点的近似坐标取为已知坐标，则该点三个坐标改正数均为零。删去固定点的三列，剩下的系数阵记为 $\boldsymbol A_1$，按 [间接平差](../误差理论与测量平差/8-间接平差) 求待定点坐标改正数及其协方差阵。令 $\boldsymbol N=\boldsymbol A_1^{\rm T}\boldsymbol P\boldsymbol A_1$，有

$$
\begin{aligned}
\delta\hat{\boldsymbol X}_1&=\boldsymbol N^{-1}\boldsymbol A_1^{\rm T}\boldsymbol P\boldsymbol l\\
\hat\sigma_0^2&=\frac{\boldsymbol V^{\rm T}\boldsymbol P\boldsymbol V}{3(m-n+1)},\qquad
\boldsymbol D_{\hat X_1}=\hat\sigma_0^2\boldsymbol N^{-1}
\end{aligned}
$$

由此还可验算多余观测数。共有 $3m$ 行误差方程，须求 $3(n-1)$ 个坐标改正数，两者相减正好是 $3(m-n+1)$。只有存在多余观测时，才能由改正数估计单位权中误差。

定权要用基线解算所得的协因数阵。即使是几何上独立的基线，同一时段共用接收机时仍可能相关，因而权阵 $\boldsymbol P$ 不一定是对角阵。

::: details 用条件平差验算四边环的改正数

仍用前例合格的那组闭合差。为便于手算，假定各分量独立等权。沿环绕行的各分量闭合差应反号平分，故

$$
\boldsymbol v_{BC}=\boldsymbol v_{CE}=\boldsymbol v_{ED}=-\boldsymbol v_{BD}
=-\frac14\boldsymbol w
=\begin{bmatrix}-4\\2\\-1\end{bmatrix}\operatorname{mm}
$$

$BD$ 的改正数与其它三条边反号。$AB,EF$ 不参加闭合条件，改正数均为零。将改正后的基线沿任意路径相加，由已知点推到同一待定点，所得坐标都相同。

:::

## 怎样纳入已有的地面坐标系

### 起算数据与转换参数

平差所得的 GPS 网要和原来的地形图、工程设计图一起使用，就要使同一个点在两套成果中的坐标尽量相符。原有控制点能提供什么坐标，决定了哪些转换参数可以求出来。

- **原有网也是 GPS 网**。若有两套三维坐标，可用 [七参数模型](./8-坐标转换#布尔沙模型)。若用的是基线向量，两端坐标相减后平移量消去，只剩三个旋转参数和一个尺度参数。至少要有三个不共线的重合点，才能给出两个不平行的向量。只给一条边，绕该边转多少都看不出来。
- **原有网为常规地面网**。通常只有平面坐标或经纬度。水准测量得到的是 [正常高](./20-高程系统与国家高程基准#正常高)，缺少准确的高程异常时不能直接当作大地高。可在位置基准点给定三维坐标，其余点只用二维坐标。采用简化的 [范士模型](./8-坐标转换#范士模型)，只求绕基准点法线的**方位旋转参数**和**尺度参数**。包括基准点在内，至少要有两个平面位置不同的重合点。

至于原有点的坐标要不要全部固定，则取决于新网的用途。

| 处理方法 | 做法及特点 |
| --- | --- |
| 独立网平差 | 只固定一个点的三维坐标。转换到地面网时可再用一个起始方位角定向。保留 GPS 网的相对精度，其余重合点的坐标可能与原成果不符 |
| 附合网平差 | 固定多个经过检核的原有点，便于加密及沿用旧图。若原有点之间不相符，强制附合会使新网变形 |
| 最优拟合 | 先作独立网平差，再用多个重合点作最小二乘拟合。各重合点可保留少量坐标差，整个网作统一的相似变换 |

### 平差和转换的三种模型

区别这三种模型时，先看平差前有没有投影，再看选了哪些坐标作未知数。

| 模型 | 平差用的观测值 | 待定点的坐标参数 | 投影、平差与转换的先后关系 |
| :---: | --- | --- | --- |
| 一 | 三维基线向量 | $X,Y,Z$ | 独立网平差，投影后再与地面网拟合 |
| 二 | 三维基线向量 | $B,L,H$ | 在地面网大地坐标系中同时平差和转换，最后投影 |
| 三 | 二维基线向量 | $x,y$ | 先投影，在高斯平面上同时平差和转换 |

**一、先作三维独立网平差，再转换到地面坐标系**。

在 WGS84 或 CGCS2000 中作上述三维平差，将空间直角坐标换算成大地坐标，再作 [高斯投影正算](./11-正形投影与高斯投影#高斯投影正算)。为使新旧两网的平面边长尺度一致，所选椭球面应尽量与原地面网的 [边长归算面](./16-城市与工程平面控制网#平面坐标系的选择) 吻合，中央子午线也要与原网一致。

记投影所得的平面坐标为 $\boldsymbol p_i=(x_i,y_i)^{\rm T}$。已知地面网起始点的坐标 $\boldsymbol p_0^{\rm old}$ 和起始边的坐标方位角 $T_{01}^{\rm old}$，由 GPS 网算得同一条边的坐标方位角为 $T_{01}$。以起始点为中心，将各边的方位角都增加 $\theta=T_{01}^{\rm old}-T_{01}$，得

$$
\boldsymbol p'_i=\boldsymbol p_0^{\rm old}+
\begin{bmatrix}
\cos\theta&-\sin\theta\\
\sin\theta&\cos\theta
\end{bmatrix}
(\boldsymbol p_i-\boldsymbol p_0)
$$

这样只作了平移、旋转，边长保持不变。若还要拟合尺度，可在旋转矩阵前乘以尺度因子 $1+\delta u$，用多个重合点的坐标差解算小的方位和尺度改正数。

::: details 平差坐标的精度怎样随坐标一起换算？

设 $\boldsymbol R$ 为 [第 8 节](./8-坐标转换#大地坐标与空间直角坐标间的微分关系) 中由大地坐标求空间直角坐标的偏导数阵，$\boldsymbol F$ 为高斯正算公式对 $B,L$ 的偏导数阵。按 [协方差传播律](../误差理论与测量平差/2-协方差阵及其传播律) 逐步计算

$$
\begin{aligned}
\boldsymbol D_{BLH}&=\boldsymbol R^{-1}\boldsymbol D_{XYZ}(\boldsymbol R^{-1})^{\rm T}\\
\boldsymbol D_{xy}&=\boldsymbol F\boldsymbol D_{BL}\boldsymbol F^{\rm T}
\end{aligned}
$$

其中 $\boldsymbol D_{BL}$ 由 $\boldsymbol D_{BLH}$ 删去大地高相应的行、列得到。若平移量和旋转角均视为已知常数，记上式平面旋转矩阵为 $\boldsymbol U$，则 $\boldsymbol D_{x'y'}=\boldsymbol U\boldsymbol D_{xy}\boldsymbol U^{\rm T}$。若转换参数也由观测值估计，还要顾及参数误差及相关性。

:::

**二、在地面网的大地坐标系中同时平差和转换**。

仍以空间基线向量为观测值，改用各点的大地坐标 $\boldsymbol q_i=(B_i,L_i,H_i)^{\rm T}$ 作参数。由 $\delta\boldsymbol X_i=\boldsymbol R_i\delta\boldsymbol q_i$，原来的误差方程变成

$$
\boldsymbol v_{ij}=\boldsymbol R_j\delta\boldsymbol q_j
-\boldsymbol R_i\delta\boldsymbol q_i-\boldsymbol l_{ij}
$$

1. 固定起始点 $P_0$ 的 $B_0,L_0,H_0$，即令 $\delta\boldsymbol q_0=\boldsymbol0$，确定全网的位置。
2. 若再固定起始大地方位角，就在各基线的方程中增列一个公共的方位旋转参数。
3. 若给定的是 $P_0$ 的三维坐标及另一点的经纬度，则两点之间的方向和距离都受到了限制，需同时增列方位旋转和尺度参数。另一点的**大地高仍是未知数**。

::: details 方位旋转参数的系数

设基准点的法线单位向量为 $\boldsymbol n_0=(\cos B_0\cos L_0,\cos B_0\sin L_0,\sin B_0)^{\rm T}$，$\boldsymbol b_{ij}^0$ 为近似空间坐标差。按绕 $\boldsymbol n_0$ 作右手正向微小转动的约定，旋转引起的向量变化垂直于法线和原向量。因而模型中新增的两项为

$$
(\boldsymbol n_0\times\boldsymbol b_{ij}^0)\varepsilon_A
+\boldsymbol b_{ij}^0\delta u
$$

固定起始点后，将起始边换算到该点的站心地平坐标系。设北、东分量为 $x,y$，则 $A=\operatorname{atan2}(y,x)$，微分得

$$
\mathrm dA=\frac{x\,\mathrm dy-y\,\mathrm dx}{x^2+y^2}
$$

令 $\mathrm dA$ 等于已知方位角减近似方位角，就增加了一个方位基准条件。注意这里用的是站心北、东分量，尚未作高斯投影。

:::

**三、先将基线向量投影到高斯平面，再平差和转换**。

将基线两端点先归算到椭球面，再投影到高斯平面，相减得到二维基线向量。只需平面坐标时，可直接以 $\Delta x,\Delta y$ 为观测值，连同方位和尺度参数一起平差。这里不能把空间基线中的 $\Delta Z$ 简单删去。

记地面网两点的近似平面坐标差为 $(\Delta x^0,\Delta y^0)^{\rm T}$，$\boldsymbol l_{ij}$ 为投影所得的观测值减该近似值。将地面网坐标差转到观测值所在的平面，以方位角增大为正，按上面的平面旋转公式取一阶项，有

$$
\boldsymbol v_{ij}=
\delta\boldsymbol p_j-\delta\boldsymbol p_i+
\begin{bmatrix}
\Delta x^0&-\Delta y^0\\
\Delta y^0&\Delta x^0
\end{bmatrix}
\begin{bmatrix}\delta u\\\varepsilon_T\end{bmatrix}
-\boldsymbol l_{ij}
$$

课件第 30 页把两个参数的系数写成了同一列。看它们各自对终点位置的影响就容易区分了。第一列沿边，改变尺度。第二列垂直于边，改变方向。例如一条正北向的边，尺度增大只使终点向北移，方位角增大只使终点向东移。

上述三种模型分别用 $(X,Y,Z)$、$(B,L,H)$ 和 $(x,y)$ 作坐标参数。对于同一个网，固定的起算数据不同，[点位精度评定](./19-控制网的定位与点位精度评定) 的结果也会不同。
