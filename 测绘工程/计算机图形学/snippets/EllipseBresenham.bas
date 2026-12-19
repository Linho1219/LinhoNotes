Option Explicit

Public Sub DrawEllipseBresenham()
  Const x0 As Long = 0
  Const y0 As Long = 0
  Dim a As Long, b As Long
  a = ThisDrawing.Utility.GetInteger("输入整数长半轴a:")
  b = ThisDrawing.Utility.GetInteger("输入整数短半轴b:")
  If a < 1 Or b < 1 Then
    MsgBox "长/短半轴必须为正整数", vbExclamation
    Exit Sub
  End If
  If a < b Then
    MsgBox "长半轴 a 不得小于短半轴 b", vbExclamation
    Exit Sub
  End If
  Dim ptC(0 To 2) As Double
  ptC(0) = x0 : ptC(1) = y0 : ptC(2) = 0
  DrawEndpoint ptC
  DrawIdealEllipse x0, y0, a, b
  DrawGrid - a - 1, a + 1, - b - 1, b + 1
  EllipseMidpointCore x0, y0, a, b
End Sub

Private Sub EllipseMidpointCore(x0 As Long, y0 As Long, _
    a As Long, b As Long)
  Dim x As Long, y As Long
  Dim D As Double, D1 As Double
  Dim a2 As Double, b2 As Double
  Dim X2 As Long, Y2 As Long
  a2 = a * a
  b2 = b * b
  ' 区域1：x 为主方向
  x = 0 : y = b
  D = 4 * b2 - 4 * a2 * b + a2
  Do While b2 * (x + 1) <= a2 * y
    DrawEllipseFourSymmetry x0, y0, x, y
    If D < 0 Then
      D = D + 4 * b2 * (2 * x + 3)
    Else
      D = D + 4 * b2 * (2 * x + 3) _
            + 4 * a2 * (-2 * y + 2)
      y = y - 1
    End If
    x = x + 1
  Loop
  ' 区域2：y 为主方向
  X2 = 2 * x + 1
  Y2 = 2 * y - 2
  D1 = b2 * X2 * X2 + a2 * Y2 * Y2 - 4 * a2 * b2
  Do While y > 0
    DrawEllipseFourSymmetry x0, y0, x, y
    If D1 < 0 Then
      D1 = D1 + 4 * b2 * (2 * x + 2) _
              + 4 * a2 * (-2 * y + 3)
      x = x + 1
    Else
      D1 = D1 + 4 * a2 * (-2 * y + 3)
    End If
    y = y - 1
  Loop
  ' 扁椭圆可能在到达长轴端点前就已取整到 y = 0
  Do While x <= a
    DrawEllipseFourSymmetry x0, y0, x, 0
    x = x + 1
  Loop
End Sub

Private Sub DrawEllipseFourSymmetry(x0 As Long, y0 As Long, _
    x As Long, y As Long)
  DrawPixel x0 + x, y0 + y
  If x <> 0 Then DrawPixel x0 - x, y0 + y
  If x <> 0 And y <> 0 Then DrawPixel x0 - x, y0 - y
  If y <> 0 Then DrawPixel x0 + x, y0 - y
End Sub

Private Sub DrawIdealEllipse(x0 As Long, y0 As Long, _
    a As Long, b As Long)
  Dim pCenter(0 To 2) As Double
  Dim pMajor(0 To 2) As Double
  Dim ell As AcadEllipse
  pCenter(0) = x0 : pCenter(1) = y0 : pCenter(2) = 0
  pMajor(0) = a : pMajor(1) = 0 : pMajor(2) = 0
  Set ell = ThisDrawing.ModelSpace.AddEllipse( _
    pCenter, pMajor, CDbl(b) / a)
  ell.color = acBlue
  ell.Update
End Sub
