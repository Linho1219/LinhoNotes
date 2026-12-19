Option Explicit

Public Sub DrawBSplineCurve()
  Const p As Long = 3
  Const steps As Long = 30
  Dim x As Variant, y As Variant
  x = Array(0#, 10#, 20#, 35#, 45#, 60#, 85#, 100#)
  y = Array(0#, 20#, 10#, 50#, 40#, 15#, 10#, 30#)

  Dim n As Long, i As Long, k As Long, samples As Long
  Dim knots() As Double, w() As Double, xy() As Double
  n = UBound(x)
  If n <> UBound(y) Then Err.Raise 5
  QuasiKnots n, p, knots
  samples = (n - p + 1) * steps
  ReDim xy(0 To 2 * samples + 1)
  For k = 0 To samples
    BasisValues n, p, knots, k / steps, w
    For i = 0 To n
      xy(2 * k) = xy(2 * k) + w(i) * x(i)
      xy(2 * k + 1) = xy(2 * k + 1) + w(i) * y(i)
    Next i
  Next k
  ThisDrawing.ModelSpace.AddLightWeightPolyline xy
  ThisDrawing.Application.ZoomExtents
End Sub

Private Sub QuasiKnots(ByVal n As Long, ByVal p As Long, knots() As Double)
  Dim i As Long
  If p < 1 Or p > n Then Err.Raise 5, , "次数应小于控制点数"
  ReDim knots(0 To n + p + 1)
  For i = p + 1 To n
    knots(i) = i - p
  Next i
  For i = n + 1 To n + p + 1
    knots(i) = n - p + 1
  Next i
End Sub

Private Sub BasisValues(ByVal n As Long, ByVal p As Long, knots() As Double, _
    ByVal u As Double, w() As Double)
  Dim i As Long, d As Long, a As Double, b As Double, value As Double
  ReDim w(0 To n + p)
  ' 两端节点重复 p + 1 次，右端点取左极限
  If u = knots(n + 1) Then
    w(n) = 1
    Exit Sub
  End If
  For i = p To n
    If knots(i) <= u And u < knots(i + 1) Then w(i) = 1
  Next i

  ' 从小到大更新，w(i + 1) 仍保存上一次数的基函数值
  For d = 1 To p
    For i = 0 To n + p - d
      a = knots(i + d) - knots(i)
      b = knots(i + d + 1) - knots(i + 1)
      value = 0
      If a > 0 Then value = (u - knots(i)) / a * w(i)
      If b > 0 Then value = value + (knots(i + d + 1) - u) / b * w(i + 1)
      w(i) = value
    Next i
  Next d
End Sub

Public Sub DrawBSplineSurface()
  Const n As Long = 5, p As Long = 3, gridSize As Double = 10
  Const lineCount As Long = 12, steps As Long = 66
  Dim z As Variant
  z = Array(Array(1, 2, 3, 5, 4, 3), Array(2, 4, 7, 10, 9, 4), _
            Array(3, 7, 12, 16, 11, 6), Array(4, 9, 15, 21, 15, 7), _
            Array(3, 6, 8, 10, 8, 5), Array(2, 4, 4, 3, 3, 2))

  Dim knots() As Double, wu() As Double, wv() As Double
  Dim xyz(0 To 3 * steps + 2) As Double, wire As Acad3DPolyline
  Dim i As Long, j As Long, k As Long, r As Long, axis As Long
  Dim s As Double, t As Double, w As Double
  QuasiKnots n, p, knots
  For axis = 0 To 1
    For r = 0 To lineCount - 1
      s = knots(n + 1) * r / (lineCount - 1)
      For k = 0 To steps
        t = knots(n + 1) * k / steps
        If axis = 0 Then
          BasisValues n, p, knots, t, wu
          BasisValues n, p, knots, s, wv
        Else
          BasisValues n, p, knots, s, wu
          BasisValues n, p, knots, t, wv
        End If

        xyz(3 * k) = 0
        xyz(3 * k + 1) = 0
        xyz(3 * k + 2) = 0
        For j = 0 To n
          For i = 0 To n
            w = wu(i) * wv(j)
            xyz(3 * k) = xyz(3 * k) + w * i * gridSize
            xyz(3 * k + 1) = xyz(3 * k + 1) + w * j * gridSize
            xyz(3 * k + 2) = xyz(3 * k + 2) + w * z(j)(i)
          Next i
        Next j
      Next k
      Set wire = ThisDrawing.ModelSpace.Add3DPoly(xyz)
      If axis = 0 Then wire.Color = acCyan Else wire.Color = acRed
    Next r
  Next axis
  ThisDrawing.Application.ZoomExtents
End Sub
