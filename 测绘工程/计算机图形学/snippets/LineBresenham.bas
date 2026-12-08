Option Explicit
'=====================================================================
' 5.2.2 直线的 Bresenham 算法
' 主入口宏：交互获取直线端点，绘制网格与理想直线，并调用 Bresenham 光栅化
'---------------------------------------------------------------------
' 模块结构：
' DrawLineBresenham - 主入口宏（用户调用）
' DrawEndpoint - 绘制端点标记（蓝色圆）
' DrawSeg - 绘制直线段（指定颜色）
' DrawGrid - 绘制单位网格
' BresenhamRasterize - Bresenham 光栅化核心算法
' DrawPixel - 绘制光栅化像素标记（红色圆）
' MinVal / MaxVal - 辅助函数
'=====================================================================
Public Sub DrawLineBresenham()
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
  '--- 执行 Bresenham 光栅化 ---
  BresenhamRasterize pt1, pt2
End Sub
'---------------------------------------------------------------------
' Bresenham 直线光栅化核心算法
' 使用中点判据在网格上逐像素标记直线经过的栅格（红色圆）
' 算法分两种情况：
' |k| < 1 — 沿 X 方向步进，中点判据决定 Y 是否步进
' |k| >= 1 — 沿 Y 方向步进，中点判据决定 X 是否步进
'---------------------------------------------------------------------
Private Sub BresenhamRasterize(pt1 As Variant, pt2 As Variant)
  '--- 将端点取整到网格坐标 ---
  Dim x1 As Long, y1 As Long, x2 As Long, y2 As Long
  x1 = CLng(Round(pt1(0)))
  y1 = CLng(Round(pt1(1)))
  x2 = CLng(Round(pt2(0)))
  y2 = CLng(Round(pt2(1)))
  Dim dx As Long, dy As Long
  dx = x2 - x1
  dy = y2 - y1
  ' 步进方向（+1 或 -1）
  Dim sx As Long, sy As Long
  If dx >= 0 Then sx = 1 Else sx = - 1
  If dy >= 0 Then sy = 1 Else sy = - 1
  ' 退化保护（两端点取整后重合）
  If dx = 0 And dy = 0 Then Exit Sub
  Dim x As Double, y As Double
  Dim i As Long, n As Long
  Dim d As Double
  '--- 垂直线（dx = 0）：仅沿 Y 步进 ---
  If dx = 0 Then
    x = x1 : y = y1
    DrawPixel x, y
    For i = 1 To Abs(dy)
      y = y + sy
      DrawPixel x, y
    Next i
    Exit Sub
  End If
  '--- 计算斜率与截距 ---
  Dim k As Double, b As Double
  k = (pt2(1) - pt1(1)) / (pt2(0) - pt1(0))
  b = pt2(1) - k * pt2(0)
  If Abs(k) < 1 Then
    '=====================================================
    ' |k| < 1：沿 X 方向步进
    ' 每步比较中点 (y + 0.5*sy) 与理想线 y = kx + b
    ' 若中点越过理想线，则 Y 步进
    '=====================================================
    n = Abs(dx)
    x = x1 : y = y1
    DrawPixel x, y
    For i = 1 To n
      x = x + sx
      d = (y + 0.5 * sy) - (k * x + b)
      If d * sy < 0 Then
        y = y + sy
      End If
      DrawPixel x, y
    Next i
  Else
    '=====================================================
    ' |k| >= 1：沿 Y 方向步进
    ' 每步比较当前 y 与理想线在 x+0.5*sx 处的值
    ' 若当前 y 越过理想线，则 X 步进
    '=====================================================
    n = Abs(dy)
    x = x1 : y = y1
    DrawPixel x, y
    For i = 1 To n
      y = y + sy
      d = y - (k * (x + 0.5 * sx) + b)
      If d * sy > 0 Then
        x = x + sx
      End If
      DrawPixel x, y
    Next i
  End If
End Sub
