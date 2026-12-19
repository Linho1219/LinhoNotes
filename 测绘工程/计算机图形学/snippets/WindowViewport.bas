Option Explicit

' 矩形参数依次为 xmin、ymin、xmax、ymax
Private Function MapWindow(ByVal xy As Variant, ByVal win As Variant, _
    ByVal vp As Variant, ByVal keepRatio As Boolean, ByVal yDown As Boolean) As Variant
  Dim sx As Double, sy As Double, x0 As Double, y0 As Double
  Dim v() As Double, i As Long
  If win(2) <= win(0) Or win(3) <= win(1) Or _
      vp(2) <= vp(0) Or vp(3) <= vp(1) Then Err.Raise 5, , "矩形宽高须为正"
  sx = (vp(2) - vp(0)) / (win(2) - win(0))
  sy = (vp(3) - vp(1)) / (win(3) - win(1))
  If keepRatio Then
    If sx > sy Then sx = sy Else sy = sx
  End If
  If yDown Then sy = -sy
  x0 = ((vp(0) + vp(2)) - sx * (win(0) + win(2))) / 2
  y0 = ((vp(1) + vp(3)) - sy * (win(1) + win(3))) / 2
  ReDim v(0 To UBound(xy))
  For i = 0 To UBound(xy) Step 2
    v(i) = sx * xy(i) + x0
    v(i + 1) = sy * xy(i + 1) + y0
  Next i
  MapWindow = v
End Function

Private Sub DrawOutline(ByVal xy As Variant, ByVal clr As AcColor)
  Dim pl As AcadLWPolyline, v() As Double, i As Long
  ReDim v(0 To UBound(xy))
  For i = 0 To UBound(xy)
    v(i) = xy(i)
  Next i
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(v)
  pl.Closed = True
  pl.Color = clr
End Sub

Public Sub DrawWindowViewport()
  Dim win As Variant, vp As Variant, xy As Variant
  win = Array(10#, 10#, 110#, 60#)
  vp = Array(150#, 0#, 350#, 150#)
  xy = Array(30, 20, 90, 20, 90, 40, 60, 55, 30, 40)
  DrawOutline Array(win(0), win(1), win(2), win(1), win(2), win(3), win(0), win(3)), acWhite
  DrawOutline Array(vp(0), vp(1), vp(2), vp(1), vp(2), vp(3), vp(0), vp(3)), acWhite
  DrawOutline xy, acBlue
  DrawOutline MapWindow(xy, win, vp, False, False), acRed
  DrawOutline MapWindow(xy, win, vp, True, False), acGreen
  ThisDrawing.Application.ZoomExtents
End Sub
