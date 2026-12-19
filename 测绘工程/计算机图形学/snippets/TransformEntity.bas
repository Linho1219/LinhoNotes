Option Explicit

Private Function XYPoint(ByVal x As Double, ByVal y As Double) As Variant
  Dim p(0 To 2) As Double
  p(0) = x: p(1) = y
  XYPoint = p
End Function

Public Sub DrawEntityTransforms()
  Dim v(0 To 7) As Double, rect As AcadLWPolyline
  Dim tilted As AcadLWPolyline, reflected As AcadLWPolyline, small As AcadLWPolyline
  Dim origin As Variant, center As Variant, m(0 To 3, 0 To 3) As Double, i As Long

  v(0) = 0: v(1) = 0
  v(2) = 200: v(3) = 0
  v(4) = 200: v(5) = 100
  v(6) = 0: v(7) = 100
  Set rect = ThisDrawing.ModelSpace.AddLightWeightPolyline(v)
  rect.Closed = True
  rect.Color = acBlue

  origin = XYPoint(0, 0)
  center = XYPoint(100, 50)
  Set tilted = rect.Copy
  tilted.Rotate center, Atn(1)
  tilted.Move origin, XYPoint(300, 0)
  tilted.Color = acRed

  Set reflected = rect.Mirror(origin, XYPoint(0, 1))
  reflected.Move origin, XYPoint(200, -140)
  reflected.Color = acCyan

  Set small = rect.Copy
  small.ScaleEntity origin, 0.5
  For i = 0 To 3
    m(i, i) = 1
  Next i
  m(0, 3) = 350: m(1, 3) = -140
  small.TransformBy m
  small.Color = acGreen
  ThisDrawing.Application.ZoomExtents
End Sub
