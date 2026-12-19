Option Explicit

Public Sub DrawBezierCurve()
  Const steps As Long = 100
  Dim x As Variant, y As Variant
  x = Array(0#, 20#, 80#, 100#)
  y = Array(0#, 60#, 60#, 0#)

  Dim i As Long, t As Double, xy() As Double
  Dim pl As AcadLWPolyline
  If UBound(x) < 1 Or UBound(x) <> UBound(y) Then Err.Raise 5
  ReDim xy(0 To 2 * UBound(x) + 1)
  For i = 0 To UBound(x)
    xy(2 * i) = x(i)
    xy(2 * i + 1) = y(i)
  Next i
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(xy)
  pl.Color = acGreen

  ReDim xy(0 To 2 * steps + 1)
  For i = 0 To steps
    t = i / steps
    xy(2 * i) = DeCasteljau(x, t)
    xy(2 * i + 1) = DeCasteljau(y, t)
  Next i
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(xy)
  pl.Color = acRed
  Debug.Print DeCasteljau(x, 0.3), DeCasteljau(y, 0.3)
  ThisDrawing.Application.ZoomExtents
End Sub

Private Function DeCasteljau(ByVal v As Variant, ByVal t As Double) As Double
  Dim q() As Double, i As Long, k As Long, n As Long
  n = UBound(v)
  ReDim q(0 To n)
  For i = 0 To n
    q(i) = v(i)
  Next i
  For k = 1 To n
    For i = 0 To n - k
      q(i) = (1 - t) * q(i) + t * q(i + 1)
    Next i
  Next k
  DeCasteljau = q(0)
End Function
