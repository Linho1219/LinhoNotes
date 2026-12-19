Option Explicit

Private Const OUTPUT_FOLDER As String = ""

Public Sub DemoClipPolygon()
  Dim win As Variant, v() As Double
  win = Array(2#, 1#, 10#, 5#)
  v = ReadXY(Array(3, 6, 0, 4, 1, 0, 5, 2, 6, 0, 12, 3, 6, 6, 4, 3), 2)
  DrawRing v, acBlue
  DrawWindow win
  If ClipPolygonXY(v, win) Then DrawRing v, acRed
  ThisDrawing.Application.ZoomExtents
End Sub

Public Sub ClipModelPolygons()
  Dim a As Variant, b As Variant, win As Variant, v() As Double
  Dim i As Long, obj As Object, n As Long
  a = ThisDrawing.Utility.GetPoint(, "指定窗口第一角点：")
  b = ThisDrawing.Utility.GetCorner(a, "指定对角点：")
  If a(0) = b(0) Or a(1) = b(1) Then Exit Sub
  win = Array(IIf(a(0) < b(0), a(0), b(0)), IIf(a(1) < b(1), a(1), b(1)), _
              IIf(a(0) > b(0), a(0), b(0)), IIf(a(1) > b(1), a(1), b(1)))
  n = ThisDrawing.ModelSpace.Count
  DrawWindow win
  For i = 0 To n - 1
    Set obj = ThisDrawing.ModelSpace.Item(i)
    If TypeOf obj Is AcadLWPolyline Then
      If IsStraightRing(obj) Then
        v = ReadXY(obj.Coordinates, 2)
        If ClipPolygonXY(v, win) Then DrawRing v, acRed
      End If
    ElseIf TypeOf obj Is Acad3DPolyline Then
      If obj.Closed And obj.Type = acSimple3DPoly Then
        v = ReadXY(obj.Coordinates, 3)
        If ClipPolygonXY(v, win) Then DrawRing v, acRed
      End If
    End If
  Next i
End Sub

Private Function IsStraightRing(ByVal pl As AcadLWPolyline) As Boolean
  Dim normal As Variant, v As Variant, i As Long
  If Not pl.Closed Then Exit Function
  normal = pl.Normal
  If normal(0) <> 0 Or normal(1) <> 0 Or normal(2) <> 1 Then Exit Function
  v = pl.Coordinates
  For i = 0 To UBound(v) \ 2
    If pl.GetBulge(i) <> 0 Then Exit Function
  Next i
  IsStraightRing = True
End Function

Private Function ReadXY(ByVal coords As Variant, ByVal stride As Long) As Double()
  Dim v() As Double, i As Long, k As Long
  ReDim v(0 To ((UBound(coords) + 1) \ stride) * 2 - 1)
  For i = 0 To UBound(coords) Step stride
    v(k) = coords(i): v(k + 1) = coords(i + 1)
    k = k + 2
  Next i
  ReadXY = v
End Function

Private Function ClipPolygonXY(ByRef v() As Double, ByVal win As Variant) As Boolean
  Dim i As Long, area2 As Double
  If Not ClipEdge(v, 0, win(0), 1) Then Exit Function
  If Not ClipEdge(v, 1, win(1), 1) Then Exit Function
  If Not ClipEdge(v, 0, win(2), -1) Then Exit Function
  If Not ClipEdge(v, 1, win(3), -1) Then Exit Function

  For i = 2 To UBound(v) - 3 Step 2
    area2 = area2 + (v(i) - v(0)) * (v(i + 3) - v(1)) _
                  - (v(i + 1) - v(1)) * (v(i + 2) - v(0))
  Next i
  ClipPolygonXY = Abs(area2) > 0.000000001
End Function

' axis 为 0、1 时分别比较 x、y，方向因子使内侧的差值非负。
Private Function ClipEdge(ByRef v() As Double, ByVal axis As Long, _
                          ByVal bound As Double, ByVal direction As Long) As Boolean
  Dim s As Long, p As Long, ds As Double, dp As Double, t As Double
  Dim result() As Double, m As Long, other As Long
  ReDim result(0 To 2 * (UBound(v) + 1) - 1)
  other = 1 - axis
  s = UBound(v) - 1
  For p = 0 To UBound(v) Step 2
    ds = direction * (v(s + axis) - bound)
    dp = direction * (v(p + axis) - bound)
    If ds * dp < 0 Then
      t = ds / (ds - dp)
      result(m + axis) = bound
      result(m + other) = v(s + other) + t * (v(p + other) - v(s + other))
      m = m + 2
    End If
    If dp >= 0 Then
      result(m) = v(p): result(m + 1) = v(p + 1)
      m = m + 2
    End If
    s = p
  Next p
  If m < 6 Then Exit Function
  ReDim Preserve result(0 To m - 1)
  v = result
  ClipEdge = True
End Function

Private Sub DrawWindow(ByVal win As Variant)
  Dim v() As Double
  v = ReadXY(Array(win(0), win(1), win(2), win(1), win(2), win(3), win(0), win(3)), 2)
  DrawRing v, acGreen
End Sub

Private Sub DrawRing(ByRef v() As Double, ByVal clr As AcColor)
  Dim pl As AcadLWPolyline
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(v)
  pl.Elevation = 0: pl.Closed = True: pl.Color = clr
End Sub

Public Sub DemoClipMap()
  Dim win As Variant
  win = Array(0#, 0#, 100#, 80#)
  DrawWindow win
  MapGroup win, "CG_等高线", 34, False, Array( _
    Array("C1", 10, Array(-10, 10, 30, 20, 75, 12, 110, 20)), _
    Array("C2", 15, Array(-10, 50, 30, 60, 60, 90, 110, 60)))
  MapGroup win, "CG_道路", acRed, False, Array( _
    Array("R1", 0, Array(-10, 25, 40, 40, 120, 30)), _
    Array("R2", 0, Array(45, -10, 40, 40, 30, 100)))
  MapGroup win, "CG_地块", acYellow, True, Array( _
    Array("P1", 0, Array(-5, 32, 20, 40, 22, 52, -5, 44)), _
    Array("P2", 0, Array(60, 0, 85, -6, 90, 10, 62, 16)))
  ThisDrawing.Application.ZoomExtents
End Sub

Private Sub MapGroup(ByVal win As Variant, ByVal layerName As String, ByVal clr As AcColor, _
                     ByVal isRing As Boolean, ByVal features As Variant)
  Dim layer As AcadLayer, item As Variant, v() As Double, seg() As Double, i As Long
  Dim fs As Object, path As String, stream As Object
  On Error Resume Next
  Set layer = ThisDrawing.Layers.Item(layerName)
  On Error GoTo 0
  If layer Is Nothing Then
    Set layer = ThisDrawing.Layers.Add(layerName)
    layer.Color = clr
  End If
  If Len(OUTPUT_FOLDER) > 0 Then
    Set fs = CreateObject("Scripting.FileSystemObject")
    path = fs.BuildPath(OUTPUT_FOLDER, layerName & ".txt")
    If fs.FileExists(path) Then
      MsgBox "已跳过现有文件 " & path
    Else
      Set stream = fs.CreateTextFile(path, False, True)
    End If
  End If
  For Each item In features
    v = ReadXY(item(2), 2)
    If isRing Then
      If ClipPolygonXY(v, win) Then PlotFeature v, True, layerName, item(0), item(1), stream
    Else
      For i = 0 To UBound(v) - 3 Step 2
        If ClipMapSegment(v, i, win, seg) Then
          PlotFeature seg, False, layerName, item(0), item(1), stream
        End If
      Next i
    End If
  Next item
  If Not stream Is Nothing Then stream.Close
End Sub

Private Function ClipMapSegment(ByRef v() As Double, ByVal i As Long, ByVal win As Variant, _
                                ByRef seg() As Double) As Boolean
  Dim dx As Double, dy As Double, lo As Double, hi As Double
  dx = v(i + 2) - v(i): dy = v(i + 3) - v(i + 1)
  If dx = 0 And dy = 0 Then Exit Function
  lo = 0: hi = 1
  If Not LimitT(-dx, v(i) - win(0), lo, hi) Then Exit Function
  If Not LimitT(dx, win(2) - v(i), lo, hi) Then Exit Function
  If Not LimitT(-dy, v(i + 1) - win(1), lo, hi) Then Exit Function
  If Not LimitT(dy, win(3) - v(i + 1), lo, hi) Then Exit Function
  ReDim seg(0 To 3)
  seg(0) = v(i) + lo * dx: seg(1) = v(i + 1) + lo * dy
  seg(2) = v(i) + hi * dx: seg(3) = v(i + 1) + hi * dy
  ClipMapSegment = True
End Function

Private Function LimitT(ByVal p As Double, ByVal q As Double, _
                        ByRef lo As Double, ByRef hi As Double) As Boolean
  If p = 0 Then
    If q < 0 Then Exit Function
  ElseIf p < 0 Then
    If q / p > lo Then lo = q / p
  Else
    If q / p < hi Then hi = q / p
  End If
  LimitT = (lo < hi)
End Function

Private Sub PlotFeature(ByRef v() As Double, ByVal isRing As Boolean, ByVal layerName As String, _
                        ByVal id As String, ByVal z As Double, ByVal stream As Object)
  Dim pl As AcadLWPolyline, row As String, i As Long
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(v)
  pl.Closed = isRing: pl.Elevation = z
  pl.Layer = layerName: pl.Color = acByLayer
  If stream Is Nothing Then Exit Sub
  row = id & "," & Trim$(Str$(z)) & "," & CStr((UBound(v) + 1) \ 2)
  For i = 0 To UBound(v)
    row = row & "," & Trim$(Str$(v(i)))
  Next i
  stream.WriteLine row
End Sub
