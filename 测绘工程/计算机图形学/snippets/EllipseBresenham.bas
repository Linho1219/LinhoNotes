Option Explicit
'=====================================================================
' 5.4.2 椭圆的中点 Bresenham 算法（教学示例代码） v3
'---------------------------------------------------------------------
' 1. 模块化：入口宏仅做调度；核心算法、四对称点绘制、网格、像素绘制等各成独立
' Sub/Function。
' 2. 椭圆中心固定为原点 (0, 0)，不再交互输入，简化示例代码。
' 3. 决策函数四倍化，全程整数运算（与 5.3.2 圆的中点 Bresenham 算法保持一致）。
' 与 v2 浮点 err 在数值上等价：D区域1 = 4*err， D区域2 = 4*err1。
' 4. 椭圆分两区域处理：
' 区域1（x 为主方向，b^2x ≤ a^2y）: 从 (0, b) 出发，每步 x 加 1
' 区域2（y 为主方向，b^2x > a^2y）: 每步 y 减 1
' 5. 椭圆只关于 x、y 轴对称，故四对称。
'=====================================================================
'================== 1. 程序入口宏 ==================
Sub DrawEllipseBresenham()
  ' 椭圆中心固定为原点，不再要求用户交互输入
  Const x0 As Long = 0
  Const y0 As Long = 0
  ' 长半轴 a 与短半轴 b：用户输入
  Dim a As Long, b As Long
  a = ThisDrawing.Utility.GetInteger("请输入椭圆的长半轴 a（整数）:")
  b = ThisDrawing.Utility.GetInteger("请输入椭圆的短半轴 b（整数）:")
  ' 输入合法性检查（同时防止 a^2*b^2 在 Long 中溢出）
  If a < 1 Or b < 1 Then
    MsgBox "长/短半轴必须为正整数！", vbExclamation
    Exit Sub
  End If
  If a < b Then
    MsgBox "本程序要求长半轴 a 不小于短半轴 b！", vbExclamation
    Exit Sub
  End If
  If a > 1000 Or b > 1000 Then
    MsgBox "为保证决策函数不溢出 Long，a、b 均应 ≤ 1000！", vbExclamation
    Exit Sub
  End If
  ' 标记椭圆中心（原点）
  Dim ptC(0 To 2) As Double
  ptC(0) = x0 : ptC(1) = y0 : ptC(2) = 0
  DrawEndpoint ptC
  ' 画理想椭圆（蓝色实线）与坐标网格
  DrawIdealEllipse x0, y0, a, b
  DrawGrid - a - 1, a + 1, - b - 1, b + 1
  ' 调用中点 Bresenham 核心算法，绘制离散像素（红点）
  EllipseMidpointRasterize x0, y0, a, b
End Sub
'================== 2. 中点 Bresenham 椭圆核心算法 ==================
Sub EllipseMidpointRasterize(x0 As Long, y0 As Long, _
    a As Long, b As Long)
  ' 算法描述（教材 5.4.2，决策函数全部整数化）：
  ' 椭圆隐式方程：F(x, y) = b^2x^2 + a^2y^2 - a^2b^2 = 0
  ' F < 0 在椭圆内，F > 0 在椭圆外。
  '
  ' 区域1（b^2x ≤ a^2y，x 为主方向）:
  ' 起点 (0, b)；每步 x 加 1。
  ' 候选 Pu(x+1, y)、Pd(x+1, y-1)；中点 M = (x+1, y-0.5)
  ' 决策函数 D = 4*F(M)（四倍化，全程整数）
  ' 在 (0, b) 处：D0 = 4b^2 - 4a^2b + a^2
  ' D < 0 → 选 Pu：D = D + 4b^2(2x+3)
  ' D ≥ 0 → 选 Pd：D = D + 4b^2(2x+3) + 4a^2(-2y+2)；y = y - 1
  ' 终止条件：b^2(x+1) > a^2y
  '
  ' 区域2（b^2x > a^2y，y 为主方向）:
  ' 接着区域1终点继续；每步 y 必减 1。
  ' 候选 Pu(x+1, y-1)、Pd(x, y-1)；中点 M = (x+0.5, y-1)
  ' 引入中间变量 X2 = 2x+1, Y2 = 2y-2，使初始决策函数全为整数：
  ' D1 = b^2ꞏX2^2 + a^2ꞏY2^2 - (2ab)^2
  ' D1 < 0 → 选 Pu：D1 = D1 + 4b^2(2x+2) + 4a^2(-2y+3)；x = x + 1
  ' D1 ≥ 0 → 选 Pd：D1 = D1 + 4a^2(-2y+3)
  ' 终止条件：y = 0（含 a 轴顶点 (a, 0) 的补画）
  Dim x As Long, y As Long
  Dim D As Long, D1 As Long
  Dim a2 As Long, b2 As Long
  Dim X2 As Long, Y2 As Long
  a2 = a * a
  b2 = b * b
  '---- 区域1：x 为主方向（决策函数已四倍化）----
  x = 0 : y = b
  D = 4 * b2 - 4 * a2 * b + a2 ' = 4(b^2 - a^2b + a^2/4)
  Do While b2 * (x + 1) <= a2 * y
    DrawEllipseFourSymmetry x0, y0, x, y
    If D < 0 Then
      ' 选 Pu(x+1, y)：四倍化增量 4*b^2(2x+3)
      D = D + 4 * b2 * (2 * x + 3)
    Else
      ' 选 Pd(x+1, y-1)：四倍化增量 4*b^2(2x+3) + 4*a^2(-2y+2)
      D = D + 4 * b2 * (2 * x + 3) + 4 * a2 * ( - 2 * y + 2)
      y = y - 1
    End If
    x = x + 1
  Loop
  '---- 区域2：y 为主方向（决策函数已四倍化）----
  ' 当前 (x, y) 是区域1结束时的位置。区域 2 的中点 M = (x+0.5, y-1)
  ' 引入 X2 = 2x+1, Y2 = 2y-2，使初始决策函数全为整数。
  X2 = 2 * x + 1
  Y2 = 2 * y - 2
  D1 = b2 * X2 * X2 + a2 * Y2 * Y2 - 4 * a2 * b2
  Do While y > 0
    DrawEllipseFourSymmetry x0, y0, x, y
    If D1 < 0 Then
      ' 选 Pu(x+1, y-1)：四倍化增量 4*[b^2(2x+2) + a^2(-2y+3)]
      D1 = D1 + 4 * b2 * (2 * x + 2) + 4 * a2 * ( - 2 * y + 3)
      x = x + 1
    Else
      ' 选 Pd(x, y-1)：四倍化增量 4*[a^2(-2y+3)]
      D1 = D1 + 4 * a2 * ( - 2 * y + 3)
    End If
    y = y - 1
  Loop
  ' 补画椭圆与 x 轴交点 (a, 0)：当 y 减至 0 时循环退出，
  ' 但 (a, 0) 顶点尚未画。四对称后会得到 (±a, 0)，是闭合椭圆的关键点。
  DrawEllipseFourSymmetry x0, y0, x, y
End Sub
'================== 3. 四对称点绘制 ==================
Sub DrawEllipseFourSymmetry(x0 As Long, y0 As Long, _
    x As Long, y As Long)
  ' 椭圆中心在 (x0, y0) 时，四对称点为：
  ' (x0+x, y0+y), (x0-x, y0+y), (x0-x, y0-y), (x0+x, y0-y)
  ' 椭圆只关于 x、y 轴对称（不像圆关于 y=x 也对称），所以只有 4 个对称点
  DrawPixel x0 + x, y0 + y
  DrawPixel x0 - x, y0 + y
  DrawPixel x0 - x, y0 - y
  DrawPixel x0 + x, y0 - y
End Sub
'================== 4. 画理想椭圆（蓝色实线） ==================
Sub DrawIdealEllipse(x0 As Long, y0 As Long, _
    a As Long, b As Long)
  ' 用 AutoCAD 的 AddEllipse 绘制精确椭圆
  ' 颜色与圆/线 Bresenham 中的"理想曲线"一致
  Dim pCenter(0 To 2) As Double
  Dim pMajor(0 To 2) As Double
  Dim ell As AcadEllipse
  pCenter(0) = x0 : pCenter(1) = y0 : pCenter(2) = 0
  pMajor(0) = x0 + a : pMajor(1) = y0 : pMajor(2) = 0
  Set ell = ThisDrawing.ModelSpace.AddEllipse( _
    pCenter, pMajor, CDbl(b) / a)
  ell.color = acBlue
  ell.Update
End Sub
