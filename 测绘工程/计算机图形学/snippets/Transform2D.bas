Option Explicit

Private Function Mat(ByVal a As Double, ByVal b As Double, _
    ByVal c As Double, ByVal d As Double, _
    Optional ByVal tx As Double = 0, Optional ByVal ty As Double = 0) As Variant
  Dim m(0 To 2, 0 To 2) As Double
  m(0, 0) = a: m(0, 1) = b: m(0, 2) = tx
  m(1, 0) = c: m(1, 1) = d: m(1, 2) = ty
  m(2, 2) = 1
  Mat = m
End Function

Private Function Translation(ByVal dx As Double, ByVal dy As Double) As Variant
  Translation = Mat(1, 0, 0, 1, dx, dy)
End Function

Private Function Rotation(ByVal angle As Double) As Variant
  Rotation = Mat(Cos(angle), -Sin(angle), Sin(angle), Cos(angle))
End Function

' 两个矩阵的行、列下标都从 0 开始
Private Function Multiply(ByVal a As Variant, ByVal b As Variant) As Variant
  Dim c() As Double, i As Long, j As Long, k As Long
  If UBound(a, 2) <> UBound(b, 1) Then Err.Raise 5, , "矩阵维数不匹配"
  ReDim c(0 To UBound(a, 1), 0 To UBound(b, 2))
  For i = 0 To UBound(a, 1)
    For j = 0 To UBound(b, 2)
      For k = 0 To UBound(a, 2)
        c(i, j) = c(i, j) + a(i, k) * b(k, j)
      Next k
    Next j
  Next i
  Multiply = c
End Function

Private Function Transpose(ByVal a As Variant) As Variant
  Dim b() As Double, i As Long, j As Long
  ReDim b(0 To UBound(a, 2), 0 To UBound(a, 1))
  For i = 0 To UBound(a, 1)
    For j = 0 To UBound(a, 2)
      b(j, i) = a(i, j)
    Next j
  Next i
  Transpose = b
End Function

' angle 为局部 x 轴相对原 x 轴的逆时针转角
Private Function AroundAxis(ByVal cx As Double, ByVal cy As Double, _
    ByVal angle As Double, ByVal op As Variant) As Variant
  Dim m As Variant, turn As Variant
  turn = Rotation(angle)
  m = Multiply(Transpose(turn), Translation(-cx, -cy))
  m = Multiply(op, m)
  m = Multiply(turn, m)
  AroundAxis = Multiply(Translation(cx, cy), m)
End Function

Private Sub PlotShape(ByVal xy As Variant, ByVal m As Variant, _
    ByVal clr As AcColor, Optional ByVal closed As Boolean = True)
  Dim i As Long, x As Double, y As Double, v() As Double, pl As AcadLWPolyline
  ReDim v(0 To UBound(xy))
  For i = 0 To UBound(xy) Step 2
    x = xy(i): y = xy(i + 1)
    v(i) = m(0, 0) * x + m(0, 1) * y + m(0, 2)
    v(i + 1) = m(1, 0) * x + m(1, 1) * y + m(1, 2)
    Debug.Print v(i), v(i + 1)
  Next i
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(v)
  pl.Closed = closed
  pl.Color = clr
End Sub

Public Sub DrawDirectionalStretch()
  Dim xy As Variant, m As Variant, angle As Double
  xy = Array(0, 0, 0, 1, 1, 1, 1, 0)
  angle = Atn(1)
  m = AroundAxis(0, 0, angle, Mat(2, 0, 0, 1))
  PlotShape xy, Mat(1, 0, 0, 1), acBlue
  PlotShape xy, m, acRed
  ThisDrawing.Application.ZoomExtents
End Sub
