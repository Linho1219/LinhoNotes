Option Explicit

Private Function SamplePoints() As Double()
  Dim raw As Variant, v() As Double
  Dim pt(0 To 2) As Double, i As Long
  raw = Array(0, 2, 2, 1, 5, 3, 6, 5, 7, 4, 10, 7, 10, 9, 8, 9, 5, 5, 3, 5)
  ReDim v(0 To UBound(raw))
  For i = 0 To UBound(raw) Step 2
    v(i) = raw(i): v(i + 1) = raw(i + 1)
    pt(0) = v(i): pt(1) = v(i + 1)
    ThisDrawing.ModelSpace.AddCircle pt, 0.1
  Next i
  SamplePoints = v
End Function

Public Sub DemoEnvelopes()
  Dim v() As Double, hull() As Double, box() As Double, best() As Double
  Dim dx As Double, dy As Double, d As Double, area As Double, minArea As Double
  Dim i As Long, j As Long
  v = SamplePoints()
  hull = GrahamHull(v)
  If UBound(hull) < 5 Then
    MsgBox "至少需要三个不共线的点"
    Exit Sub
  End If
  minArea = BoundingBox(hull, 1, 0, best)
  DrawRing best, acBlue
  j = UBound(hull) - 1
  For i = 0 To UBound(hull) Step 2
    dx = hull(i) - hull(j): dy = hull(i + 1) - hull(j + 1)
    d = Sqr(dx * dx + dy * dy)
    area = BoundingBox(hull, dx / d, dy / d, box)
    If area < minArea Then
      minArea = area: best = box
    End If
    j = i
  Next i
  DrawRing best, acGreen
  DrawRing hull, acRed
  ThisDrawing.Application.ZoomExtents
End Sub

Private Function GrahamHull(ByRef v() As Double) As Double()
  Dim idx() As Long, stack() As Long, hull() As Double
  Dim i As Long, j As Long, k As Long, n As Long, baseIdx As Long, top As Long
  n = (UBound(v) + 1) \ 2
  ReDim idx(0 To n - 1): ReDim stack(0 To n - 1)
  For i = 0 To n - 1
    k = 2 * i: idx(i) = k
    If v(k + 1) < v(baseIdx + 1) Or _
       (v(k + 1) = v(baseIdx + 1) And v(k) < v(baseIdx)) Then baseIdx = k
  Next i
  idx(baseIdx \ 2) = 0: idx(0) = baseIdx

  ' 极角相同时近点先入栈，扫描时被远点替换。
  For i = 2 To n - 1
    k = idx(i): j = i
    Do While j > 1
      If Turn(v, baseIdx, idx(j - 1), k) > 0 Then Exit Do
      If Turn(v, baseIdx, idx(j - 1), k) = 0 Then
        If Dist2(v, baseIdx, idx(j - 1)) <= Dist2(v, baseIdx, k) Then Exit Do
      End If
      idx(j) = idx(j - 1): j = j - 1
    Loop
    idx(j) = k
  Next i

  stack(0) = baseIdx
  For i = 1 To n - 1
    k = idx(i)
    If Dist2(v, baseIdx, k) > 0 Then
      Do While top >= 1
        If Turn(v, stack(top - 1), stack(top), k) > 0 Then Exit Do
        top = top - 1
      Loop
      top = top + 1: stack(top) = k
    End If
  Next i
  ReDim hull(0 To 2 * top + 1)
  For i = 0 To top
    hull(2 * i) = v(stack(i)): hull(2 * i + 1) = v(stack(i) + 1)
  Next i
  GrahamHull = hull
End Function

Private Function Turn(ByRef v() As Double, ByVal a As Long, ByVal b As Long, ByVal c As Long) As Double
  Turn = (v(b) - v(a)) * (v(c + 1) - v(a + 1)) - (v(b + 1) - v(a + 1)) * (v(c) - v(a))
End Function

Private Function Dist2(ByRef v() As Double, ByVal a As Long, ByVal b As Long) As Double
  Dist2 = (v(b) - v(a)) ^ 2 + (v(b + 1) - v(a + 1)) ^ 2
End Function

' 将顶点投影到 (c, s)、(-s, c)，取极值后逆变换四角。
Private Function BoundingBox(ByRef v() As Double, ByVal c As Double, ByVal s As Double, _
                             ByRef box() As Double) As Double
  Dim i As Long, x As Double, y As Double
  Dim xMin As Double, yMin As Double, xMax As Double, yMax As Double
  For i = 0 To UBound(v) Step 2
    x = c * v(i) + s * v(i + 1)
    y = -s * v(i) + c * v(i + 1)
    If i = 0 Or x < xMin Then xMin = x
    If i = 0 Or x > xMax Then xMax = x
    If i = 0 Or y < yMin Then yMin = y
    If i = 0 Or y > yMax Then yMax = y
  Next i
  ReDim box(0 To 7)
  For i = 0 To 6 Step 2
    If i = 0 Or i = 6 Then x = xMin Else x = xMax
    If i < 4 Then y = yMin Else y = yMax
    box(i) = c * x - s * y: box(i + 1) = s * x + c * y
  Next i
  BoundingBox = (xMax - xMin) * (yMax - yMin)
End Function

Private Sub DrawRing(ByRef v() As Double, ByVal clr As AcColor)
  Dim pl As AcadLWPolyline
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(v)
  pl.Closed = True: pl.Elevation = 0: pl.Color = clr
End Sub

Public Sub DemoAlphaShape()
  Const alpha As Double = 2.6
  Dim v() As Double, i As Long, j As Long, dx As Double, dy As Double
  Dim mx As Double, my As Double, d2 As Double, h As Double, ln As AcadLine
  Dim a(0 To 2) As Double, b(0 To 2) As Double
  v = SamplePoints()
  For i = 0 To UBound(v) Step 2
    For j = i + 2 To UBound(v) Step 2
      d2 = Dist2(v, i, j)
      If d2 > 0 And d2 <= 4 * alpha ^ 2 Then
        a(0) = v(i): a(1) = v(i + 1)
        b(0) = v(j): b(1) = v(j + 1)
        dx = b(0) - a(0): dy = b(1) - a(1)
        mx = (a(0) + b(0)) / 2: my = (a(1) + b(1)) / 2
        h = Sqr(alpha ^ 2 / d2 - 0.25)
        If EmptyDisk(v, mx - h * dy, my + h * dx, alpha) Or _
           EmptyDisk(v, mx + h * dy, my - h * dx, alpha) Then
          Set ln = ThisDrawing.ModelSpace.AddLine(a, b)
          ln.Color = acRed
        End If
      End If
    Next j
  Next i
  ThisDrawing.Application.ZoomExtents
End Sub

Private Function EmptyDisk(ByRef v() As Double, ByVal x As Double, ByVal y As Double, _
                           ByVal r As Double) As Boolean
  Dim i As Long
  For i = 0 To UBound(v) Step 2
    If (v(i) - x) ^ 2 + (v(i + 1) - y) ^ 2 < r ^ 2 * (1 - 0.0000000001) Then Exit Function
  Next i
  EmptyDisk = True
End Function
