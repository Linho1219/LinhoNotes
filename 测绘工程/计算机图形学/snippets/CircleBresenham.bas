Option Explicit

Public Sub DrawCircleBresenham()
  ' 输入半径，圆心固定为原点 (0, 0)
  Dim r As Long
  r = ThisDrawing.Utility.GetInteger("输入整数半径:")
  If r < 1 Then
    MsgBox "半径必须为正整数", vbExclamation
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
  CircleBresenhamCore r
End Sub

' 中点 Bresenham 核心算法，四倍形式
Sub CircleBresenhamCore(r As Long)
  Dim x As Long, y As Long
  Dim D As Long
  Dim pt(0 To 2) As Double
  ' 起点 P(0, r)，沿 x 轴正方向步进
  x = 0
  y = r
  D = 5 - 4 * r ' 初始决策值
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

' 八对称点绘制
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

' 画理想圆（蓝色）
Sub DrawIdealCircle(r As Long)
  Dim pCircle As AcadCircle
  Dim pCenter(0 To 2) As Double
  Set pCircle = ThisDrawing.ModelSpace
                           .AddCircle(pCenter, r)
  pCircle.color = acBlue
End Sub
