Option Explicit
'=====================================================================
' 5.3.2 圆的中点 Bresenham 算法（教学示例代码）
'---------------------------------------------------------------------
' 1. 模块化：入口宏仅做调度；核心算法、八对称点绘制、网格、像素绘制等各成独立
' Sub/Function
' 2. 决策函数采用"四倍方法"（D = 4d），全程整数运算，避免 1.25 - r 这类浮点初值
' 3. 圆心固定在原点 (0, 0)，突出算法本身
'=====================================================================
'================== 1. 程序入口宏 ==================
Sub DrawCircleBresenham()
  ' 半径通过对话框输入；圆心固定为原点 (0, 0)
  Dim r As Long
  r = ThisDrawing.Utility.GetInteger("请输入圆的半径（整数）:")
  If r < 1 Then
    MsgBox "半径必须为正整数！", vbExclamation
    Exit Sub
  End If
  ' 端点 P(0, r) 标注于第一象限，作为起点参考
  Dim ptStart(0 To 2) As Double
  ptStart(0) = 0 : ptStart(1) = r : ptStart(2) = 0
  DrawEndpoint ptStart
  ' 画理想圆（蓝色实线）与坐标网格
  DrawIdealCircle r
  DrawGrid - r - 1, r + 1, - r - 1, r + 1
  ' 调用中点 Bresenham 核心算法，绘制离散像素（红点）
  CircleBresenhamRasterize r
End Sub
'================== 2. 中点 Bresenham 核心算法 ==================
Sub CircleBresenhamRasterize(r As Long)
  ' 算法描述（教材 5.3.2）：
  ' 起点 P(0, r)，沿 x 轴正方向步进。
  ' 决策函数 D = 4·F(M)，M 为候选 Pu、Pd 的中点 (x+1, y-0.5)
  ' D < 0 → 选 Pu(x+1, y)，y 不变，x 增 1
  ' D >= 0 → 选 Pd(x+1, y-1)，y 减 1，x 增 1
  ' 终止条件：x > y
  '
  ' 整数递推公式（D = 4d，全整数运算）：
  ' D0 = 5 - 4r （对应 d0 = 1.25 - r）
  ' D < 0 → D = D + 8 * x + 12 （选 Pu：x 已 +1）
  ' D >= 0 → D = D + 8 * x - 8 * y + 20（选 Pd：x、y 已更新）
  Dim x As Long, y As Long
  Dim D As Long
  Dim pt(0 To 2) As Double
  x = 0
  y = r
  D = 5 - 4 * r ' 初始决策值（四倍形式）
  ' 第一象限 1/8 圆弧：当 x > y 时算法结束
  Do While x <= y
    ' 利用圆心在原点的八对称性，绘制 8 个对称点
    DrawCircleEightSymmetry x, y
    ' 决策与递推
    If D < 0 Then
      D = D + 8 * x + 12 ' 选 Pu
    Else
      D = D + 8 * x - 8 * y + 20 ' 选 Pd
      y = y - 1
    End If
    x = x + 1
  Loop
End Sub
'================== 3. 八对称点绘制 ==================
Sub DrawCircleEightSymmetry(x As Long, y As Long)
  ' 圆心在原点时，八对称点为：
  ' (±x, ±y) 与 (±y, ±x) 共 8 个组合
  Dim pt(0 To 2) As Double
  pt(2) = 0
  pt(0) = x : pt(1) = y : DrawPixel pt(0), pt(1)
  pt(0) = y : pt(1) = x : DrawPixel pt(0), pt(1)
  pt(0) = y : pt(1) = - x : DrawPixel pt(0), pt(1)
  pt(0) = x : pt(1) = - y : DrawPixel pt(0), pt(1)
  pt(0) = - x : pt(1) = - y : DrawPixel pt(0), pt(1)
  pt(0) = - y : pt(1) = - x : DrawPixel pt(0), pt(1)
  pt(0) = - y : pt(1) = x : DrawPixel pt(0), pt(1)
  pt(0) = - x : pt(1) = y : DrawPixel pt(0), pt(1)
End Sub
'================== 4. 画理想圆（蓝色） ==================
Sub DrawIdealCircle(r As Long)
  ' 用 360 段多段线近似画圆，颜色与 DDA-v2 中的"理想直线"一致
  Dim pCircle As AcadCircle
  Dim pCenter(0 To 2) As Double
  Set pCircle = ThisDrawing.ModelSpace.AddCircle(pCenter, r)
  pCircle.color = acBlue
End Sub
