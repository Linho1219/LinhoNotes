Option Explicit
'=====================================================================
' 5.2.1 直线的数值微分法（DDA）
' 主入口宏：交互获取直线端点，绘制网格与理想直线，并调用 DDA 光栅化
'---------------------------------------------------------------------
' 模块结构：
' DrawLineDDA - 主入口宏（用户调用）
' DrawEndpoint - 绘制端点标记（蓝色圆）
' DrawSeg - 绘制直线段（指定颜色）
' DrawGrid - 绘制单位网格
' DDARasterize - DDA 光栅化核心算法
' DrawPixel - 绘制光栅化像素标记（红色圆）
' MinVal / MaxVal - 辅助函数
'=====================================================================
Public Sub DrawLineDDA()
  Dim pt1 As Variant, pt2 As Variant
  '--- 获取直线两端点 ---
  pt1 = ThisDrawing.Utility.GetPoint(, "指定第一点")
  pt2 = ThisDrawing.Utility.GetPoint(pt1, "指定第二点")
  '--- 绘制端点标记与理想直线 ---
  DrawEndpoint pt1
  DrawEndpoint pt2
  DrawSeg pt1, pt2, acBlue
  '--- 计算网格包围范围 ---
  Dim xMin As Double, xMax As Double
  Dim yMin As Double, yMax As Double
  xMin = MinVal(CDbl(pt1(0)), CDbl(pt2(0)))
  xMax = MaxVal(CDbl(pt1(0)), CDbl(pt2(0)))
  yMin = MinVal(CDbl(pt1(1)), CDbl(pt2(1)))
  yMax = MaxVal(CDbl(pt1(1)), CDbl(pt2(1)))
  '--- 绘制单位网格 ---
  DrawGrid xMin, xMax, yMin, yMax
  '--- 执行 DDA 光栅化 ---
  DDARasterize pt1, pt2, xMin, yMin
End Sub
'---------------------------------------------------------------------
' 绘制端点标记（蓝色圆，半径 0.5）
'---------------------------------------------------------------------
Private Sub DrawEndpoint(pt As Variant)
  Dim cir As AcadCircle
  Set cir = ThisDrawing.ModelSpace.AddCircle(pt, 0.5)
  cir.color = acBlue
  cir.Update
End Sub
'---------------------------------------------------------------------
' 绘制直线段（指定颜色）
'---------------------------------------------------------------------
Private Sub DrawSeg(pt1 As Variant, pt2 As Variant, clr As AcColor)
  Dim ln As AcadLine
  Set ln = ThisDrawing.ModelSpace.AddLine(pt1, pt2)
  ln.color = clr
  ln.Update
End Sub
'---------------------------------------------------------------------
' 绘制单位网格（间距 = 1）
'---------------------------------------------------------------------
Private Sub DrawGrid(xMin As Double, xMax As Double, _
    yMin As Double, yMax As Double)
  Dim i As Long
  Dim nCols As Long, nRows As Long
  Dim sp(0 To 2) As Double, ep(0 To 2) As Double
  Dim gridLine As AcadLine
  nCols = CLng(xMax - xMin)
  nRows = CLng(yMax - yMin)
  sp(2) = 0 : ep(2) = 0
  ' 竖线（沿 X 方向）
  For i = Int(xMin) To - Int( - xMax)
    sp(0) = i : sp(1) = Int(yMin)
    ep(0) = i : ep(1) = - Int( - yMax)
    Set gridLine = ThisDrawing.ModelSpace.AddLine(sp, ep)
    gridLine.Update
  Next i
  ' 横线（沿 Y 方向）
  For i = Int(yMin) To - Int( - yMax)
    sp(0) = Int(xMin) : sp(1) = i
    ep(0) = - Int( - xMax) : ep(1) = i
    Set gridLine = ThisDrawing.ModelSpace.AddLine(sp, ep)
    gridLine.Update
  Next i
End Sub
'---------------------------------------------------------------------
' DDA 直线光栅化核心算法
' 在网格上逐像素标记直线经过的栅格（红色圆）
'---------------------------------------------------------------------
Private Sub DDARasterize(pt1 As Variant, pt2 As Variant, _
    xMin As Double, yMin As Double)
  Dim dx As Double, dy As Double, steps As Double
  dx = pt2(0) - pt1(0)
  dy = pt2(1) - pt1(1)
  ' 步数：取 X、Y 增量绝对值较大者
  If Abs(dx) >= Abs(dy) Then
    steps = Abs(dx)
  Else
    steps = Abs(dy)
  End If
  ' 退化保护（两端点重合）
  If steps < 1 Then Exit Sub
  ' 每步增量
  Dim xInc As Double, yInc As Double
  xInc = dx / steps
  yInc = dy / steps
  ' 当前坐标（从起点出发）
  Dim x As Double, y As Double
  x = pt1(0)
  y = pt1(1)
  ' 逐步行进并标记像素
  Dim i As Long, n As Long
  n = CLng(steps)
  DrawPixel Round(pt1(0)), Round(pt1(1))
  For i = 1 To n
    x = x + xInc
    y = y + yInc
    DrawPixel Round(x), Round(y)
  Next i
End Sub
'---------------------------------------------------------------------
' 绘制光栅化像素标记（红色圆，半径 0.5）
'---------------------------------------------------------------------
Private Sub DrawPixel(x As Double, y As Double)
  Dim pt(0 To 2) As Double
  Dim cir As AcadCircle
  pt(0) = x : pt(1) = y : pt(2) = 0
  Set cir = ThisDrawing.ModelSpace.AddCircle(pt, 0.5)
  cir.color = acRed
  cir.Update
End Sub
'---------------------------------------------------------------------
' 辅助函数：取较小值
'---------------------------------------------------------------------
Private Function MinVal(a As Double, b As Double) As Double
  If a < b Then MinVal = a Else MinVal = b
End Function
'---------------------------------------------------------------------
' 辅助函数：取较大值
'---------------------------------------------------------------------
Private Function MaxVal(a As Double, b As Double) As Double
  If a > b Then MaxVal = a Else MaxVal = b
End Function
