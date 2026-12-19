Option Explicit

Public Sub DrawLineBresenham()
  Dim pt1 As Variant, pt2 As Variant
  pt1 = ThisDrawing.Utility.GetPoint(, "指定第一点")
  pt2 = ThisDrawing.Utility.GetPoint(pt1, "指定第二点")
  DrawEndpoint pt1
  DrawEndpoint pt2
  DrawSeg pt1, pt2, acBlue
  Dim xMin As Double, xMax As Double
  Dim yMin As Double, yMax As Double
  xMin = MinVal(CDbl(pt1(0)), CDbl(pt2(0)))
  xMax = MaxVal(CDbl(pt1(0)), CDbl(pt2(0)))
  yMin = MinVal(CDbl(pt1(1)), CDbl(pt2(1)))
  yMax = MaxVal(CDbl(pt1(1)), CDbl(pt2(1)))
  DrawGrid xMin, xMax, yMin, yMax
  BresenhamCore pt1, pt2
End Sub

Private Sub BresenhamCore(pt1 As Variant, pt2 As Variant)
  Dim x As Long, y As Long, dx As Long, dy As Long, sx As Long, sy As Long
  Dim i As Long, d As Long
  x = CLng(pt1(0)): y = CLng(pt1(1))
  dx = CLng(pt2(0)) - x: dy = CLng(pt2(1)) - y
  sx = Sgn(dx): sy = Sgn(dy)
  dx = Abs(dx): dy = Abs(dy)
  DrawPixel x, y
  If dx >= dy Then
    d = 2 * dy - dx
    For i = 1 To dx
      x = x + sx
      If d > 0 Then
        y = y + sy
        d = d - 2 * dx
      End If
      d = d + 2 * dy
      DrawPixel x, y
    Next i
  Else
    d = 2 * dx - dy
    For i = 1 To dy
      y = y + sy
      If d > 0 Then
        x = x + sx
        d = d - 2 * dy
      End If
      d = d + 2 * dx
      DrawPixel x, y
    Next i
  End If
End Sub
