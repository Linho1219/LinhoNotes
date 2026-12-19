Option Explicit

Public Sub DrawCircleBresenham()
  Dim r As Long
  r = ThisDrawing.Utility.GetInteger("输入整数半径:")
  If r < 1 Then
    MsgBox "半径必须为正整数", vbExclamation
    Exit Sub
  End If
  Dim ptStart(0 To 2) As Double
  ptStart(0) = 0 : ptStart(1) = r : ptStart(2) = 0
  DrawEndpoint ptStart
  DrawIdealCircle r
  DrawGrid - r - 1, r + 1, - r - 1, r + 1
  CircleBresenhamCore r
End Sub

Private Sub CircleBresenhamCore(r As Long)
  Dim x As Long, y As Long
  Dim D As Long
  x = 0
  y = r
  D = 5 - 4 * r ' 初始决策值
  Do While x <= y
    DrawCircleEightSymmetry x, y
    If D < 0 Then
      D = D + 8 * x + 12 ' 选 Pu
    Else
      D = D + 8 * x - 8 * y + 20 ' 选 Pd
      y = y - 1
    End If
    x = x + 1
  Loop
End Sub

Private Sub DrawCircleEightSymmetry(x As Long, y As Long)
  DrawPixel x, y
  If x <> 0 Then DrawPixel -x, y
  If y <> 0 Then DrawPixel x, -y
  If x <> 0 And y <> 0 Then DrawPixel -x, -y
  If x = y Then Exit Sub
  DrawPixel y, x
  If y <> 0 Then DrawPixel -y, x
  If x <> 0 Then DrawPixel y, -x
  If x <> 0 And y <> 0 Then DrawPixel -y, -x
End Sub

Private Sub DrawIdealCircle(r As Long)
  Dim pCircle As AcadCircle
  Dim pCenter(0 To 2) As Double
  Set pCircle = ThisDrawing.ModelSpace.AddCircle(pCenter, r)
  pCircle.color = acBlue
End Sub
