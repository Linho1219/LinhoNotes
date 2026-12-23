Option Explicit

Public Sub PickAndDrawAkima()
  PickContour True
End Sub

Public Sub PickAndDrawQuadratic()
  PickContour False
End Sub

Private Sub PickContour(ByVal useAkima As Boolean)
  Dim x() As Double, y() As Double, i As Long, n As Long
  Dim pt As Variant, z As Double, choice As String
  On Error GoTo Cancelled
  With ThisDrawing.Utility
    .InitializeUserInput 7
    n = .GetInteger(vbCrLf & "型值点个数: ")
    .InitializeUserInput 0, "O C"
    choice = .GetKeyword(vbCrLf & "曲线类型 [不闭合(O)/闭合(C)] <O>: ")
    ReDim x(0 To n - 1): ReDim y(0 To n - 1)
    For i = 0 To n - 1
      pt = .GetPoint(, vbCrLf & "指定第 " & (i + 1) & " 点: ")
      x(i) = pt(0): y(i) = pt(1)
    Next i
  End With
  On Error GoTo 0
  DrawContour x, y, n, 0, UCase$(choice) = "C", useAkima, Not useAkima
  ThisDrawing.Application.ZoomExtents
Cancelled:
End Sub
