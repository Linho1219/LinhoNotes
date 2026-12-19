Option Explicit

Public Sub DrawNaturalSpline()
  Const steps As Long = 30
  Dim x As Variant, y As Variant
  x = Array(0#, 15#, 25#, 50#, 80#, 100#)
  y = Array(0#, 20#, 15#, 45#, 25#, 30#)

  Dim n As Long, i As Long, k As Long, j As Long
  Dim h() As Double, slope() As Double, upper() As Double, m() As Double
  Dim pivot As Double, t As Double, a As Double, xy() As Double
  n = UBound(x)
  If n < 1 Or n <> UBound(y) Then Err.Raise 5, , "请给出至少两对坐标"
  ReDim h(0 To n - 1), slope(0 To n - 1), upper(0 To n), m(0 To n)
  For i = 0 To n - 1
    h(i) = x(i + 1) - x(i)
    If h(i) <= 0 Then Err.Raise 5, , "横坐标应严格递增"
    slope(i) = (y(i + 1) - y(i)) / h(i)
  Next i

  ' 追赶法，m(0) 与 m(n) 保持为 0
  For i = 1 To n - 1
    pivot = 2 * (h(i - 1) + h(i)) - h(i - 1) * upper(i - 1)
    upper(i) = h(i) / pivot
    m(i) = (6 * (slope(i) - slope(i - 1)) - h(i - 1) * m(i - 1)) / pivot
  Next i
  For i = n - 1 To 1 Step -1
    m(i) = m(i) - upper(i) * m(i + 1)
  Next i

  ReDim xy(0 To 2 * n * steps + 1)
  For i = 0 To n - 1
    For k = 0 To steps - 1
      t = k / steps
      a = 1 - t
      xy(j) = x(i) + t * h(i)
      xy(j + 1) = a * y(i) + t * y(i + 1) + h(i) ^ 2 / 6 * _
          ((a ^ 3 - a) * m(i) + (t ^ 3 - t) * m(i + 1))
      j = j + 2
    Next k
  Next i
  xy(j) = x(n)
  xy(j + 1) = y(n)
  ThisDrawing.ModelSpace.AddLightWeightPolyline xy
  ThisDrawing.Application.ZoomExtents
End Sub
