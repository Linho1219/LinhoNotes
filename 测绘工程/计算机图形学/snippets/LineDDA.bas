Option Explicit

Public Sub DrawLineDDA()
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
  DDACore pt1, pt2
End Sub

Private Sub DDACore(pt1 As Variant, pt2 As Variant)
  Dim dx As Double, dy As Double, n As Long, i As Long
  dx = pt2(0) - pt1(0)
  dy = pt2(1) - pt1(1)
  n = -Int(-MaxVal(Abs(dx), Abs(dy)))
  DrawPixel Round(pt1(0)), Round(pt1(1))
  If n = 0 Then Exit Sub
  For i = 1 To n
    DrawPixel Round(pt1(0) + i * dx / n), Round(pt1(1) + i * dy / n)
  Next i
End Sub
