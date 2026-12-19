Option Explicit

Private Const Tol As Double = 0.000000001

Public Sub DemoClipByBoundary()
  Dim v() As Double, pl As AcadLWPolyline, raw As Variant, i As Long
  raw = Array(0, 0, 10, 0, 10, 8, 5, 4, 0, 8)
  ReDim v(0 To UBound(raw))
  For i = 0 To UBound(raw)
    v(i) = raw(i)
  Next i
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(v)
  pl.Closed = True: pl.Elevation = 0: pl.Color = acGreen

  SplitLine v, -2, 6, 12, 6
  Randomize
  For i = 1 To 6
    SplitLine v, -2, 10 * Rnd - 1, 12, 10 * Rnd - 1
  Next i
  ThisDrawing.Application.ZoomExtents
End Sub

Private Sub SplitLine(ByRef v() As Double, ByVal x As Double, ByVal y As Double, _
                      ByVal x2 As Double, ByVal y2 As Double)
  Dim dx As Double, dy As Double, len2 As Double, ex As Double, ey As Double
  Dim ax As Double, ay As Double, det As Double, t As Double, u As Double
  Dim cuts() As Double, n As Long, i As Long, j As Long
  dx = x2 - x: dy = y2 - y: len2 = dx * dx + dy * dy
  If len2 = 0 Then Exit Sub
  ReDim cuts(0 To UBound(v) + 2)
  cuts(0) = 0: cuts(1) = 1: n = 2
  j = UBound(v) - 1
  For i = 0 To UBound(v) Step 2
    ax = v(j) - x: ay = v(j + 1) - y
    ex = v(i) - v(j): ey = v(i + 1) - v(j + 1)
    det = dx * ey - dy * ex
    If Abs(det) > Tol Then
      t = (ax * ey - ay * ex) / det
      u = (ax * dy - ay * dx) / det
      If u >= 0 And u <= 1 Then InsertCut cuts, n, t
    ElseIf Abs(ax * dy - ay * dx) <= Tol Then
      ' 共线时把边的两端投影到待裁线段上。
      InsertCut cuts, n, (ax * dx + ay * dy) / len2
      InsertCut cuts, n, ((ax + ex) * dx + (ay + ey) * dy) / len2
    End If
    j = i
  Next i

  Dim a(0 To 2) As Double, b(0 To 2) As Double, ln As AcadLine
  For i = 1 To n - 1
    a(0) = x + cuts(i - 1) * dx: a(1) = y + cuts(i - 1) * dy
    b(0) = x + cuts(i) * dx: b(1) = y + cuts(i) * dy
    Set ln = ThisDrawing.ModelSpace.AddLine(a, b)
    t = (cuts(i - 1) + cuts(i)) / 2
    If InPolygon(v, x + t * dx, y + t * dy) Then
      ln.Color = acRed
    Else
      ln.Color = acBlue
    End If
  Next i
End Sub

Private Sub InsertCut(ByRef cuts() As Double, ByRef n As Long, ByVal t As Double)
  Dim i As Long, j As Long
  If t <= 0 Or t >= 1 Then Exit Sub
  For i = 0 To n - 1
    If Abs(t - cuts(i)) <= Tol Then Exit Sub
    If t < cuts(i) Then Exit For
  Next i
  For j = n To i + 1 Step -1
    cuts(j) = cuts(j - 1)
  Next j
  cuts(i) = t: n = n + 1
End Sub

Private Function InPolygon(ByRef v() As Double, ByVal x As Double, ByVal y As Double) As Boolean
  Dim i As Long, j As Long, ax As Double, ay As Double, bx As Double, by As Double
  Dim inside As Boolean
  j = UBound(v) - 1
  For i = 0 To UBound(v) Step 2
    ax = v(j) - x: ay = v(j + 1) - y
    bx = v(i) - x: by = v(i + 1) - y
    If Abs(ax * by - ay * bx) <= Tol And ax * bx + ay * by <= Tol Then
      InPolygon = True
      Exit Function
    End If
    If (ay > 0) Xor (by > 0) Then
      If ax - ay * (bx - ax) / (by - ay) > 0 Then inside = Not inside
    End If
    j = i
  Next i
  InPolygon = inside
End Function
