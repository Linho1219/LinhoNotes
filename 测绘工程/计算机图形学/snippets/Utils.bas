Option Explicit

Public Sub DrawPixel(ByVal x As Double, ByVal y As Double)
  Dim pt(0 To 2) As Double
  Dim cir As AcadCircle
  pt(0) = x : pt(1) = y : pt(2) = 0
  Set cir = ThisDrawing.ModelSpace.AddCircle(pt, 0.5)
  cir.color = acRed
  cir.Update
End Sub

Public Sub DrawEndpoint(pt As Variant)
  Dim cir As AcadCircle
  Set cir = ThisDrawing.ModelSpace.AddCircle(pt, 0.5)
  cir.color = acBlue
  cir.Update
End Sub

Public Sub DrawSeg(pt1 As Variant, pt2 As Variant, clr As AcColor)
  Dim ln As AcadLine
  Set ln = ThisDrawing.ModelSpace.AddLine(pt1, pt2)
  ln.color = clr
  ln.Update
End Sub

Public Sub DrawGrid(ByVal xMin As Double, ByVal xMax As Double, _
    ByVal yMin As Double, ByVal yMax As Double)
  Dim i As Long
  Dim sp(0 To 2) As Double, ep(0 To 2) As Double
  Dim gridLine As AcadLine
  sp(2) = 0 : ep(2) = 0
  For i = Int(xMin) To - Int( - xMax)
    sp(0) = i : sp(1) = Int(yMin)
    ep(0) = i : ep(1) = - Int( - yMax)
    Set gridLine = ThisDrawing.ModelSpace.AddLine(sp, ep)
    gridLine.Update
  Next i
  For i = Int(yMin) To - Int( - yMax)
    sp(0) = Int(xMin) : sp(1) = i
    ep(0) = - Int( - xMax) : ep(1) = i
    Set gridLine = ThisDrawing.ModelSpace.AddLine(sp, ep)
    gridLine.Update
  Next i
End Sub

Public Function MinVal(ByVal a As Double, ByVal b As Double) As Double
  If a < b Then MinVal = a Else MinVal = b
End Function

Public Function MaxVal(ByVal a As Double, ByVal b As Double) As Double
  If a > b Then MaxVal = a Else MaxVal = b
End Function

Public Function ReadGridPolygon(xs() As Long, ys() As Long, ByRef n As Long) As Boolean
  Dim pt As Variant, i As Long, j As Long
  Dim xMin As Long, xMax As Long, yMin As Long, yMax As Long
  Dim a(0 To 2) As Double, b(0 To 2) As Double
  On Error GoTo Cancelled
  With ThisDrawing.Utility
    .InitializeUserInput 7
    n = .GetInteger(vbCrLf & "顶点数（至少 3 个，无需重复首点）: ")
    If n < 3 Then Exit Function
    ReDim xs(1 To n), ys(1 To n)
    For i = 1 To n
      pt = .GetPoint(, vbCrLf & "指定第 " & i & " 个顶点: ")
      xs(i) = CLng(pt(0)): ys(i) = CLng(pt(1))
    Next i
  End With
  On Error GoTo 0
  If xs(1) = xs(n) And ys(1) = ys(n) Then n = n - 1
  If n < 3 Then Exit Function

  xMin = xs(1): xMax = xs(1): yMin = ys(1): yMax = ys(1)
  For i = 1 To n
    xMin = MinVal(xMin, xs(i)): xMax = MaxVal(xMax, xs(i))
    yMin = MinVal(yMin, ys(i)): yMax = MaxVal(yMax, ys(i))
    j = i Mod n + 1
    a(0) = xs(i): a(1) = ys(i)
    b(0) = xs(j): b(1) = ys(j)
    DrawSeg a, b, acBlue
    DrawEndpoint a
  Next i
  DrawGrid xMin - 1, xMax + 1, yMin - 1, yMax + 1
  ReadGridPolygon = True
Cancelled:
End Function
