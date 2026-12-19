Option Explicit

Public Sub DrawHermiteSpline()
  Dim x As Variant, y As Variant
  x = Array(0#, 15#, 25#, 50#, 80#, 100#)
  y = Array(0#, 20#, 15#, 45#, 25#, 30#)
  DrawCubicBezierSpline x, y, 30
  ThisDrawing.Application.ZoomExtents
End Sub

Public Sub DrawHermiteSegment()
  DrawCubicBezierSpline Array(0#, 100#), Array(0#, 0#), 30, _
      Array(60#, 60#), Array(180#, -180#)
  ThisDrawing.Application.ZoomExtents
End Sub

Private Function Tangents(ByVal v As Variant) As Variant
  Dim n As Long, i As Long, m() As Double
  n = UBound(v)
  ReDim m(0 To n)
  m(0) = v(1) - v(0)
  For i = 1 To n - 1
    m(i) = (v(i + 1) - v(i - 1)) / 2
  Next i
  m(n) = v(n) - v(n - 1)
  Tangents = m
End Function

Private Sub DrawCubicBezierSpline(ByVal x As Variant, ByVal y As Variant, _
    ByVal steps As Long, Optional ByVal tx As Variant, Optional ByVal ty As Variant)
  Dim n As Long, i As Long, k As Long, j As Long
  Dim xy() As Double, t As Double
  Dim h00 As Double, h01 As Double, h10 As Double, h11 As Double
  n = UBound(x)
  If n < 1 Or n <> UBound(y) Or steps < 1 Then Err.Raise 5

  ' 两侧共用同一切向量，且每段参数区间均为 [0, 1]，保证一阶导数连续
  If IsMissing(tx) Then tx = Tangents(x)
  If IsMissing(ty) Then ty = Tangents(y)
  If UBound(tx) <> n Or UBound(ty) <> n Then Err.Raise 5

  ReDim xy(0 To 2 * n * steps + 1)
  For i = 0 To n - 1
    For k = 0 To steps - 1
      t = k / steps
      h01 = 3 * t ^ 2 - 2 * t ^ 3
      h00 = 1 - h01
      h10 = t * (1 - t) ^ 2
      h11 = t ^ 2 * (t - 1)
      xy(j) = h00 * x(i) + h01 * x(i + 1) + h10 * tx(i) + h11 * tx(i + 1)
      xy(j + 1) = h00 * y(i) + h01 * y(i + 1) + h10 * ty(i) + h11 * ty(i + 1)
      j = j + 2
    Next k
  Next i
  xy(j) = x(n)
  xy(j + 1) = y(n)
  ThisDrawing.ModelSpace.AddLightWeightPolyline xy
End Sub
