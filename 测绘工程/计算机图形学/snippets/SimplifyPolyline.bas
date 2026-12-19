Option Explicit

Public Sub DemoSimplify()
  Dim raw As Variant, v() As Double, i As Long
  raw = Array(0, 0, 1, 0.4, 2, 0.2, 3, 2, 4, 2.3, 5, 1.4, _
              6, 0, 7, 0.1, 8, 1, 9, 1.4, 10, 0.3, 11, 0)
  ReDim v(0 To UBound(raw))
  For i = 0 To UBound(raw)
    v(i) = raw(i)
  Next i
  DrawPath v, acBlue
  SimplifyPath v, 0.8, True
  For i = 1 To UBound(v) Step 2
    v(i) = v(i) - 4
  Next i
  DrawPath v, acBlue
  SimplifyPath v, 0.8, False
  ThisDrawing.Application.ZoomExtents
End Sub

Public Sub SimplifyPickedLine()
  Dim obj As Object, pick As Variant, pl As AcadLWPolyline, normal As Variant
  Dim v() As Double, i As Long, eps As Double, useDP As Boolean
  ThisDrawing.Utility.GetEntity obj, pick, "选择一条不闭合的轻量多段线："
  If Not TypeOf obj Is AcadLWPolyline Then Exit Sub
  Set pl = obj
  If pl.Closed Then Exit Sub
  normal = pl.Normal
  If normal(0) <> 0 Or normal(1) <> 0 Or normal(2) <> 1 Then Exit Sub
  v = pl.Coordinates
  For i = 0 To UBound(v) \ 2 - 1
    If pl.GetBulge(i) <> 0 Then Exit Sub
  Next i
  eps = ThisDrawing.Utility.GetReal("指定简化容差：")
  If eps < 0 Then Exit Sub
  useDP = (MsgBox("是：Douglas-Peucker" & vbCrLf & "否：垂距限值法", vbYesNo) = vbYes)
  SimplifyPath v, eps, useDP
End Sub

Private Sub SimplifyPath(ByRef v() As Double, ByVal eps As Double, ByVal useDP As Boolean)
  Dim keep() As Boolean, result() As Double, i As Long, k As Long, last As Long
  last = UBound(v) - 1
  ReDim keep(0 To last)
  keep(0) = True: keep(last) = True
  If useDP Then
    SplitDP v, keep, 0, last, eps
  Else
    ScanPath v, keep, last, eps
  End If
  ReDim result(0 To UBound(v))
  For i = 0 To last Step 2
    If keep(i) Then
      result(k) = v(i): result(k + 1) = v(i + 1)
      k = k + 2
    End If
  Next i
  ReDim Preserve result(0 To k - 1)
  If useDP Then DrawPath result, acRed Else DrawPath result, acGreen
End Sub

Private Sub SplitDP(ByRef v() As Double, ByRef keep() As Boolean, _
                    ByVal a As Long, ByVal b As Long, ByVal eps As Double)
  Dim i As Long, k As Long, d As Double, dMax As Double
  For i = a + 2 To b - 2 Step 2
    d = SegmentDistance(v, a, b, i)
    If d > dMax Then
      dMax = d: k = i
    End If
  Next i
  If dMax <= eps Then Exit Sub
  keep(k) = True
  SplitDP v, keep, a, k, eps
  SplitDP v, keep, k, b, eps
End Sub

Private Sub ScanPath(ByRef v() As Double, ByRef keep() As Boolean, ByVal last As Long, ByVal eps As Double)
  Dim a As Long, b As Long, i As Long
  For b = 4 To last Step 2
    For i = a + 2 To b - 2 Step 2
      If SegmentDistance(v, a, b, i) > eps Then
        a = b - 2
        keep(a) = True
        Exit For
      End If
    Next i
  Next b
End Sub

Private Function SegmentDistance(ByRef v() As Double, ByVal a As Long, _
                                 ByVal b As Long, ByVal i As Long) As Double
  Dim dx As Double, dy As Double, x As Double, y As Double, len2 As Double, t As Double
  dx = v(b) - v(a): dy = v(b + 1) - v(a + 1)
  x = v(i) - v(a): y = v(i + 1) - v(a + 1)
  len2 = dx * dx + dy * dy
  If len2 > 0 Then t = (x * dx + y * dy) / len2
  If t < 0 Then t = 0
  If t > 1 Then t = 1
  SegmentDistance = Sqr((x - t * dx) ^ 2 + (y - t * dy) ^ 2)
End Function

Private Sub DrawPath(ByRef v() As Double, ByVal clr As AcColor)
  Dim pl As AcadLWPolyline
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(v)
  pl.Elevation = 0: pl.Color = clr
End Sub
