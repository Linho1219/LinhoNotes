Option Explicit

Private Function ProjectPoint(ByVal x As Double, ByVal y As Double, ByVal z As Double, _
    ByVal angle As Double, ByVal distance As Double, ByVal perspective As Boolean) As Variant
  Dim yr As Double, zr As Double, factor As Double, p(0 To 2) As Double
  yr = y * Cos(angle) - z * Sin(angle)
  zr = y * Sin(angle) + z * Cos(angle) + 5
  factor = 1
  If perspective Then
    If zr <= 0 Then Err.Raise 5, , "顶点须在视点前方"
    factor = distance / zr
  End If
  p(0) = x * factor: p(1) = yr * factor
  ProjectPoint = p
End Function

Private Sub DrawCube(ByVal perspective As Boolean, ByVal xOffset As Double, ByVal clr As AcColor)
  Dim p(0 To 7) As Variant, q As Variant, edge As AcadLine
  Dim i As Long, bit As Variant, x As Double, y As Double, z As Double
  For i = 0 To 7
    ' 编号的低三位分别决定 x、y、z 的正负
    x = IIf((i And 1) = 0, -1, 1)
    y = IIf((i And 2) = 0, -1, 1)
    z = IIf((i And 4) = 0, -1, 1)
    q = ProjectPoint(x, y, z, 4 * Atn(1) / 6, 5, perspective)
    q(0) = q(0) + xOffset
    p(i) = q
  Next i
  For i = 0 To 7
    For Each bit In Array(1, 2, 4)
      If (i And bit) = 0 Then
        Set edge = ThisDrawing.ModelSpace.AddLine(p(i), p(i + bit))
        edge.Color = clr
      End If
    Next bit
  Next i
End Sub

Public Sub DrawCubeProjections()
  DrawCube False, 0, acBlue
  DrawCube True, 4, acRed
  ThisDrawing.Application.ZoomExtents
End Sub
