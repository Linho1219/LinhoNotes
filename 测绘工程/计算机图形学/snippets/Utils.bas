Option Explicit

' 绘制光栅化像素标记（红色圆，半径 0.5）
Public Sub DrawPixel(x As Double, y As Double)
  Dim pt(0 To 2) As Double
  Dim cir As AcadCircle
  pt(0) = x : pt(1) = y : pt(2) = 0
  Set cir = ThisDrawing.ModelSpace.AddCircle(pt, 0.5)
  cir.color = acRed
  cir.Update
End Sub

' 绘制端点标记（蓝色圆，半径 0.5）
Public Sub DrawEndpoint(pt As Variant)
  Dim cir As AcadCircle
  Set cir = ThisDrawing.ModelSpace.AddCircle(pt, 0.5)
  cir.color = acBlue
  cir.Update
End Sub

' 绘制直线段
Public Sub DrawSeg(pt1 As Variant, pt2 As Variant, clr As AcColor)
  Dim ln As AcadLine
  Set ln = ThisDrawing.ModelSpace.AddLine(pt1, pt2)
  ln.color = clr
  ln.Update
End Sub

' 绘制单位网格（间距 = 1）
Public Sub DrawGrid(xMin As Double, xMax As Double, _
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

' 辅助函数：取较小值
Public Function MinVal(a As Double, b As Double) As Double
  If a < b Then MinVal = a Else MinVal = b
End Function

' 辅助函数：取较大值
Public Function MaxVal(a As Double, b As Double) As Double
  If a > b Then MaxVal = a Else MaxVal = b
End Function
