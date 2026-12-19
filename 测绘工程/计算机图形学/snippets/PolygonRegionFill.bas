Option Explicit

Public Sub DrawPolygonRegionFill()
  Dim xs() As Long, ys() As Long, n As Long
  If Not ReadGridPolygon(xs, ys, n) Then Exit Sub
  Dim seedPt As Variant
  Dim seedX As Long, seedY As Long
  On Error Resume Next
  seedPt = ThisDrawing.Utility.GetPoint(, _
    "请在多边形内部点取一个种子点（内部任选一像素）: ")
  If Err.Number <> 0 Then Exit Sub
  On Error GoTo 0
  If Not IsArray(seedPt) Then Exit Sub
  seedX = Int(seedPt(0) + 0.5)
  seedY = Int(seedPt(1) + 0.5)
  If Not IsInsidePolygon(seedX, seedY, xs, ys, n) Then
    MsgBox "种子点不在多边形内部！请重新点取。", vbExclamation
    Exit Sub
  End If
  Dim choice As String
  On Error Resume Next
  ThisDrawing.Utility.InitializeUserInput 0, "S J C"
  choice = ThisDrawing.Utility.GetKeyword( _
    "选择区域填充算法 [简单4连通(S)/简单8连通(J)/扫描线4连通(C)] <S>: ")
  If Err.Number <> 0 Then Exit Sub ' Esc 退出
  On Error GoTo 0
  If Len(choice) = 0 Then choice = "S" ' Enter 接受默认
  Select Case UCase$(choice)
    Case "S": FillPolygonSimpleSeed xs, ys, n, seedX, seedY, 4
    Case "J": FillPolygonSimpleSeed xs, ys, n, seedX, seedY, 8
    Case "C": FillPolygonScanlineSeed xs, ys, n, seedX, seedY
  End Select
End Sub

Private Function IsInsidePolygon(ByVal x As Double, ByVal y As Double, _
    xs() As Long, ys() As Long, ByVal n As Long) As Boolean
  Dim i As Long, j As Long
  Dim xi As Double, yi As Double, xj As Double, yj As Double
  Dim xCross As Double, inside As Boolean
  inside = False
  j = n
  For i = 1 To n
    xi = xs(i) : yi = ys(i)
    xj = xs(j) : yj = ys(j)
    ' 半开区间避免重复统计顶点，水平边不参加求交
    If (yi > y) <> (yj > y) Then
      xCross = xi + (y - yi) * (xj - xi) / (yj - yi)
      If x < xCross Then
        inside = Not inside
      End If
    End If
    j = i
  Next i
  IsInsidePolygon = inside
End Function

Private Sub FillPolygonSimpleSeed(xs() As Long, ys() As Long, _
    ByVal n As Long, _
    ByVal seedX As Long, ByVal seedY As Long, _
    ByVal connectivity As Long)
  Const STACK_CAP As Long = 100000
  Dim stackX() As Long, stackY() As Long
  ReDim stackX(1 To STACK_CAP), stackY(1 To STACK_CAP)
  Dim top As Long, cx As Long, cy As Long
  Dim xMin As Long, xMax As Long, yMin As Long, yMax As Long
  Dim k As Long, nbr As Long
  Dim i As Long
  xMin = xs(1) : xMax = xs(1) : yMin = ys(1) : yMax = ys(1)
  For i = 2 To n
    xMin = MinVal(xMin, xs(i)) : xMax = MaxVal(xMax, xs(i))
    yMin = MinVal(yMin, ys(i)) : yMax = MaxVal(yMax, ys(i))
  Next i
  Dim filled() As Boolean
  ReDim filled(0 To yMax - yMin + 3, 0 To xMax - xMin + 3)
  ' 邻接方向数组（前 4 项为 4 连通，后 4 项为 8 连通扩展）
  Dim dx(1 To 8) As Long, dy(1 To 8) As Long
  dx(1) = 0 : dy(1) = 1
  dx(2) = 1 : dy(2) = 0
  dx(3) = 0 : dy(3) = - 1
  dx(4) = - 1 : dy(4) = 0
  dx(5) = 1 : dy(5) = 1 ' 8 连通：对角方向
  dx(6) = 1 : dy(6) = - 1
  dx(7) = - 1 : dy(7) = - 1
  dx(8) = - 1 : dy(8) = 1
  If connectivity = 4 Then nbr = 4 Else nbr = 8
  top = 0
  PushPoint stackX, stackY, top, seedX, seedY
  Do While PopPoint(stackX, stackY, top, cx, cy)
    If IsInsidePolygon(cx, cy, xs, ys, n) Then
      If Not filled(cy - yMin + 1, cx - xMin + 1) Then
        DrawPixel CDbl(cx), CDbl(cy)
        filled(cy - yMin + 1, cx - xMin + 1) = True
        For k = 1 To nbr
          If top < STACK_CAP Then
            PushPoint stackX, stackY, top, cx + dx(k), cy + dy(k)
          End If
        Next k
      End If
    End If
    If top >= STACK_CAP Then
      MsgBox "栈空间溢出（STACK_CAP = " & STACK_CAP & "）！", _
        vbExclamation
      Exit Sub
    End If
  Loop
End Sub

Private Sub FillPolygonScanlineSeed(xs() As Long, ys() As Long, _
    ByVal n As Long, ByVal seedX As Long, ByVal seedY As Long)
  Const STACK_CAP As Long = 100000
  Dim stackX() As Long, stackY() As Long
  ReDim stackX(1 To STACK_CAP), stackY(1 To STACK_CAP)
  Dim top As Long, cx As Long, cy As Long
  Dim xL As Long, xR As Long, nx As Long, ny As Long
  Dim xMin As Long, xMax As Long, yMin As Long, yMax As Long
  Dim i As Long
  xMin = xs(1) : xMax = xs(1) : yMin = ys(1) : yMax = ys(1)
  For i = 2 To n
    xMin = MinVal(xMin, xs(i)) : xMax = MaxVal(xMax, xs(i))
    yMin = MinVal(yMin, ys(i)) : yMax = MaxVal(yMax, ys(i))
  Next i
  Dim filled() As Boolean
  ReDim filled(0 To yMax - yMin + 3, 0 To xMax - xMin + 3)
  top = 0
  PushPoint stackX, stackY, top, seedX, seedY
  Do While PopPoint(stackX, stackY, top, cx, cy)
    If IsInsidePolygon(cx, cy, xs, ys, n) And _
         Not filled(cy - yMin + 1, cx - xMin + 1) Then
      ' 沿当前扫描线左右扩展
      xL = cx
      Do While xL > xMin And _
          IsInsidePolygon(xL - 1, cy, xs, ys, n) And _
           Not filled(cy - yMin + 1, xL - 1 - xMin + 1)
        xL = xL - 1
      Loop
      xR = cx
      Do While xR < xMax And _
          IsInsidePolygon(xR + 1, cy, xs, ys, n) And _
           Not filled(cy - yMin + 1, xR + 1 - xMin + 1)
        xR = xR + 1
      Loop
      For i = xL To xR
        DrawPixel CDbl(i), CDbl(cy)
        filled(cy - yMin + 1, i - xMin + 1) = True
      Next i
      ' 每条相邻扫描线上的连续区间只取一个种子
      For ny = cy - 1 To cy + 1 Step 2
        nx = xL
        Do While nx <= xR
          Do While nx <= xR And _
              ( Not IsInsidePolygon(nx, ny, xs, ys, n) Or _
              filled(ny - yMin + 1, nx - xMin + 1))
            nx = nx + 1
          Loop
          If nx <= xR Then
            If top < STACK_CAP Then
              PushPoint stackX, stackY, top, nx, ny
            End If
            Do While nx <= xR And _
                IsInsidePolygon(nx, ny, xs, ys, n) And _
                 Not filled(ny - yMin + 1, nx - xMin + 1)
              nx = nx + 1
            Loop
          End If
        Loop
      Next ny
    End If
    If top >= STACK_CAP Then
      MsgBox "栈空间溢出（STACK_CAP = " & STACK_CAP & "）！", _
        vbExclamation
      Exit Sub
    End If
  Loop
End Sub

' 栈原语（与简单/扫描线种子填充共用）
Private Sub PushPoint(stackX() As Long, stackY() As Long, ByRef top As Long, _
    ByVal x As Long, ByVal y As Long)
  top = top + 1
  stackX(top) = x
  stackY(top) = y
End Sub

Private Function PopPoint(stackX() As Long, stackY() As Long, _
    ByRef top As Long, ByRef x As Long, ByRef y As Long) As Boolean
  If top < 1 Then
    PopPoint = False
    Exit Function
  End If
  x = stackX(top)
  y = stackY(top)
  top = top - 1
  PopPoint = True
End Function
