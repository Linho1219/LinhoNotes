# 大地测量公式汇总

## 地球椭球的表达

### 扁率、偏心率

- 扁率 $\alpha=\dfrac{a-b}a$，反扁率 $1/\alpha$
- 第一偏心率 $e=\dfrac{\sqrt{a^2-b^2}}a$，有 $1-e^2=\dfrac{b^2}{a^2}$
- 第二偏心率 $e'=\dfrac{\sqrt{a^2-b^2}}b$，有 $1+e'^2=\dfrac{a^2}{b^2}$

关系：

$$
\begin{gathered}
e^2=2\alpha-\alpha^2 \\
(1-e^2)(1+e'^2)=1
\end{gathered}
$$

### 一般方程

- 椭球方程：$\dfrac{X^2}{a^2}+\dfrac{Y^2}{a^2}+\dfrac{Z^2}{b^2}=1$
- 子午圈方程：与 $Y=X\tan L$ 联立
- 平行圈方程：与 $Z=Z_0$ 联立

### 三个纬度关系

归化纬度 $u$、大地纬度 $B$、球心纬度 $\varphi$ 的关系：

$$
\tan\varphi=\frac ba\tan u=\frac{b^2}{a^2}\tan B
$$

### 椭球参数方程

辅助量：

$$
W=\sqrt{1-e^2\sin^2B},\qquad N=\frac aW
$$

三种纬度参数选择：

$$
\begin{aligned}
\boxed{u+L}&
\begin{cases}
X=a\cos u\cos L \\
Y=a\cos u\sin L \\
Z=b\sin u
\end{cases} \\[2.5em]

\boxed{B+L}&
\begin{cases}
X=N\cos B\cos L \\
Y=N\cos B\sin L \\
Z=N(1-e^2)\sin B
\end{cases}

\\[2.5em]

\boxed{\varphi+L}&
\begin{cases}
X=a\cos\varphi\cos L\sqrt{\dfrac{1-e^2}{1-e^2\cos^2\varphi}} \\[1em]
Y=a\cos\varphi\sin L\sqrt{\dfrac{1-e^2}{1-e^2\cos^2\varphi}} \\[1em]
Z=a\sin\varphi\sqrt{\dfrac{1-e^2}{1-e^2\cos^2\varphi}}
\end{cases}
\end{aligned}
$$

## 地球椭球的性质

### 切向量与法向量

- 子午圈单位切向量 $\boldsymbol e_N=\begin{bmatrix}-\sin B\cos L\\-\sin B\sin L\\\cos B\\\end{bmatrix}$
- 平行圈单位切向量 $\boldsymbol e_E=\begin{bmatrix}-\sin L\\\cos L\\0\\\end{bmatrix}$
- 单位法向量 $\boldsymbol n=\begin{bmatrix}\cos B\cos L\\\cos B\sin L\\\sin B\end{bmatrix}$

### 曲率半径

- 子午圈曲率半径 $M=\dfrac{a(1-e^2)}{W^3}$
- 卯酉圈曲率半径 $N=\dfrac aW$
  - 平行圈半径 $N\cos B$
- 平均曲率半径 $R=\sqrt{MN}=\dfrac{a\sqrt{1-e^2}}{W^2}$
  - 任意方向曲率半径 $R_A=\dfrac{MN}{N\cos^2A+M\sin^2A}$

大小关系：$N\ge R\ge M$，南北两极取等得到极曲率半径：

$$
c=N_{90^\circ}=R_{90^\circ}=M_{90^\circ}=\frac a{\sqrt{1-e^2}}
$$

### 弧长

- 通用推导式 $\mathrm dS=\sqrt{M^2\mathrm dB^2+N^2\cos^2B\cdot\mathrm dL^2}$
- 子午线弧长 $S\approx M_m\Delta B\left(1+\dfrac18e^2\cos 2B_m\Delta B^2 \right)$
  - 进一步近似可取 $S\approx M_m\Delta B$
- 平行圈弧长 $S=N\cos B\Delta L$

## 大地线

### 大地线的二阶微分方程

使用第一偏心率：

$$
\begin{gathered}
\frac{\mathrm d^2B}{\mathrm dS^2}
+\frac{3e^2\sin B\cos B}{W^2}
 \left(\frac{\mathrm dB}{\mathrm dS} \right)^2
+\frac {W^2\sin B\cos B}{1-e^2}
 \left(\frac{\mathrm dL}{\mathrm dS} \right)^2
=0
\\[1em]
\frac{\mathrm d^2L}{\mathrm dS^2}
-\frac{2(1-e^2)\tan B}{W^2}
\frac{\mathrm dB}{\mathrm dS}\frac{\mathrm dL}{\mathrm dS}
=0
\end{gathered}
$$

使用第二偏心率：

$$
\begin{gathered}
\frac{\mathrm d^2B}{\mathrm dS^2}
+\frac{3t\eta^2}{V^2}
 \left(\frac{\mathrm dB}{\mathrm dS} \right)^2
+V^2t\cos^2B
 \left(\frac{\mathrm dL}{\mathrm dS} \right)^2
=0
\\[1em]
\frac{\mathrm d^2L}{\mathrm dS^2}
-\frac{2t}{V^2}
\frac{\mathrm dB}{\mathrm dS}\frac{\mathrm dL}{\mathrm dS}
=0
\end{gathered}
$$

其中 $V=\sqrt{1+e'^2\cos^2B}$，$\eta=e'\cos B$，$t=\tan B$。

### 大地线的一阶微分方程

$$
\frac{\mathrm dB}{\mathrm dS}=\frac{\cos A}M,\quad
\frac{\mathrm dL}{\mathrm dS}=\frac{\sin A}{N\cos B},\quad
\frac{\mathrm dA}{\mathrm dS}=\frac{\tan B}N\sin A
$$

### 大地线的曲率

$$
k=k_n=\frac{\cos^2A}M+\frac{\sin^2A}N
$$

### 克莱劳定理

大地线上各点的平行圈半径，与该点的大地线方位角的正弦之积为常数。

$$
N\cos B\sin A=r_B\sin A=C
$$
