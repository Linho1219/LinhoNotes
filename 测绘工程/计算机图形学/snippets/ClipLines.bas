Option Explicit

Private Const LeftBit As Long = 1
Private Const RightBit As Long = 2
Private Const BottomBit As Long = 4
Private Const TopBit As Long = 8

Public Sub DemoClipLines()
  Dim win As Variant, seg As Variant
  win = Array(0#, 0#, 200#, 200#)
  DrawWindow win
  For Each seg In Array(Array(50, 50, 150, 150), Array(-50, 100, 250, 100), _
                        Array(-50, -50, -10, -10), Array(-50, 180, 20, 250))
    DrawLineXY seg(0), seg(1), seg(2), seg(3), acBlue
    DrawClipped win, seg(0), seg(1), seg(2), seg(3), False
  Next seg
  ThisDrawing.Application.ZoomExtents
End Sub

Public Sub ClipModelLines()
  Dim a As Variant, b As Variant, win As Variant, useLB As Boolean
  Dim i As Long, obj As Object
  a = ThisDrawing.Utility.GetPoint(, "指定窗口第一角点：")
  b = ThisDrawing.Utility.GetCorner(a, "指定对角点：")
  If a(0) = b(0) Or a(1) = b(1) Then Exit Sub
  win = Array(IIf(a(0) < b(0), a(0), b(0)), IIf(a(1) < b(1), a(1), b(1)), _
              IIf(a(0) > b(0), a(0), b(0)), IIf(a(1) > b(1), a(1), b(1)))
  useLB = (MsgBox("是：Liang-Barsky" & vbCrLf & "否：Cohen-Sutherland", vbYesNo) = vbYes)
  DrawWindow win
  For i = ThisDrawing.ModelSpace.Count - 1 To 0 Step -1
    Set obj = ThisDrawing.ModelSpace.Item(i)
    If TypeOf obj Is AcadLine Then
      a = obj.StartPoint: b = obj.EndPoint
      DrawClipped win, a(0), a(1), b(0), b(1), useLB
    End If
  Next i
End Sub

Private Sub DrawClipped(ByVal win As Variant, ByVal x1 As Double, ByVal y1 As Double, _
                        ByVal x2 As Double, ByVal y2 As Double, ByVal useLB As Boolean)
  Dim visible As Boolean
  If useLB Then
    visible = LiangBarsky(win, x1, y1, x2, y2)
  Else
    visible = CohenSutherland(win, x1, y1, x2, y2)
  End If
  If visible Then DrawLineXY x1, y1, x2, y2, acRed
End Sub

Private Function OutCode(ByVal win As Variant, ByVal x As Double, ByVal y As Double) As Long
  Dim c As Long
  If x < win(0) Then c = c Or LeftBit
  If x > win(2) Then c = c Or RightBit
  If y < win(1) Then c = c Or BottomBit
  If y > win(3) Then c = c Or TopBit
  OutCode = c
End Function

Private Function CohenSutherland(ByVal win As Variant, ByRef x1 As Double, ByRef y1 As Double, _
                                 ByRef x2 As Double, ByRef y2 As Double) As Boolean
  Dim c1 As Long, c2 As Long, c As Long, x As Double, y As Double
  Do
    c1 = OutCode(win, x1, y1): c2 = OutCode(win, x2, y2)
    If (c1 Or c2) = 0 Then
      CohenSutherland = True
      Exit Function
    End If
    If (c1 And c2) <> 0 Then Exit Function

    If c1 <> 0 Then c = c1 Else c = c2
    If (c And (TopBit Or BottomBit)) <> 0 Then
      If (c And TopBit) <> 0 Then y = win(3) Else y = win(1)
      x = x1 + (x2 - x1) * (y - y1) / (y2 - y1)
    Else
      If (c And RightBit) <> 0 Then x = win(2) Else x = win(0)
      y = y1 + (y2 - y1) * (x - x1) / (x2 - x1)
    End If
    If c1 <> 0 Then
      x1 = x: y1 = y
    Else
      x2 = x: y2 = y
    End If
  Loop
End Function

Private Function LiangBarsky(ByVal win As Variant, ByRef x1 As Double, ByRef y1 As Double, _
                              ByRef x2 As Double, ByRef y2 As Double) As Boolean
  Dim dx As Double, dy As Double, p As Variant, q As Variant
  Dim tIn As Double, tOut As Double, r As Double, i As Long
  dx = x2 - x1: dy = y2 - y1
  p = Array(-dx, dx, -dy, dy)
  q = Array(x1 - win(0), win(2) - x1, y1 - win(1), win(3) - y1)
  tIn = 0: tOut = 1
  For i = 0 To 3
    If p(i) = 0 Then
      If q(i) < 0 Then Exit Function
    Else
      r = q(i) / p(i)
      If p(i) < 0 Then
        If r > tIn Then tIn = r
      Else
        If r < tOut Then tOut = r
      End If
      If tIn > tOut Then Exit Function
    End If
  Next i
  x2 = x1 + tOut * dx: y2 = y1 + tOut * dy
  x1 = x1 + tIn * dx: y1 = y1 + tIn * dy
  LiangBarsky = True
End Function

Private Sub DrawLineXY(ByVal x1 As Double, ByVal y1 As Double, _
                       ByVal x2 As Double, ByVal y2 As Double, ByVal clr As AcColor)
  Dim a(0 To 2) As Double, b(0 To 2) As Double, obj As AcadEntity
  a(0) = x1: a(1) = y1: b(0) = x2: b(1) = y2
  If x1 = x2 And y1 = y2 Then
    Set obj = ThisDrawing.ModelSpace.AddPoint(a)
  Else
    Set obj = ThisDrawing.ModelSpace.AddLine(a, b)
  End If
  obj.Color = clr
End Sub

Private Sub DrawWindow(ByVal win As Variant)
  Dim v(0 To 7) As Double, pl As AcadLWPolyline
  v(0) = win(0): v(1) = win(1): v(2) = win(2): v(3) = win(1)
  v(4) = win(2): v(5) = win(3): v(6) = win(0): v(7) = win(3)
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(v)
  pl.Elevation = 0: pl.Closed = True: pl.Color = acGreen
End Sub
