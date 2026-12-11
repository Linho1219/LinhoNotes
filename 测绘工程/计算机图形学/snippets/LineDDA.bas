Option Explicit

Public Sub DrawLineDDA()
  Dim pt1 As Variant, pt2 As Variant
  ' 获取直线两端点
  pt1 = ThisDrawing.Utility.GetPoint(, "指定第一点")
  pt2 = ThisDrawing.Utility.GetPoint(pt1, "指定第二点")
  ' 绘制端点标记与理想直线
  DrawEndpoint pt1
  DrawEndpoint pt2
  DrawSeg pt1, pt2, acBlue
  ' 计算网格包围范围
  Dim xMin As Double, xMax As Double
  Dim yMin As Double, yMax As Double
  xMin = MinVal(CDbl(pt1(0)), CDbl(pt2(0)))
  xMax = MaxVal(CDbl(pt1(0)), CDbl(pt2(0)))
  yMin = MinVal(CDbl(pt1(1)), CDbl(pt2(1)))
  yMax = MaxVal(CDbl(pt1(1)), CDbl(pt2(1)))
  ' 绘制单位网格
  DrawGrid xMin, xMax, yMin, yMax
  ' 执行 DDA 光栅化
  DDARasterize pt1, pt2, xMin, yMin
End Sub

' DDA 直线光栅化核心算法
' 在网格上逐像素标记直线经过的栅格（红色圆）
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
