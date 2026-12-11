Option Explicit
'=====================================================================
' 5.5.3 多边形的区域填充算法（种子填充，教学示例代码）
'=====================================================================
'================== 1. 程序入口宏 ==================
Sub DrawPolygonRegionFill()
  Dim xsD() As Double, ysD() As Double
  Dim xs() As Long, ys() As Long
  Dim n As Long, i As Long, j As Long
  ' ---- 步骤 A：复用第 3 章 3.7.4 通用取点函数输入多边形顶点
  ' （≥4 个，整数网格）----
  If Not GetPointsByUserInput(xsD, ysD, n, 4, "多边形顶点") Then Exit Sub
  ' ---- Double → Long 转换：第 5 章算法均采用整数网格坐标 ----
  ' （VBA 不允许把 Double 数组直接传给 Long 数组参数；
  ' 函数默认 snapGrid=True，坐标已四舍五入到整数，转换无精度损失）
  ReDim xs(1 To n) : ReDim ys(1 To n)
  For i = 1 To n
    xs(i) = CLng(xsD(i)) : ys(i) = CLng(ysD(i))
  Next i
  ' ---- 步骤 B：用户点取多边形内部的种子点 ----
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
  ' ---- 步骤 C：让用户在命令行选择填充算法与连通性（关键字方式，无对话框）----
  ' 提示格式: [简单4连通(S)/简单8连通(J)/扫描线4连通(C)] <S>:
  ' 用户直接键入 S / J / C（大小写均可）或按 Enter 接受默认 S
  Dim choice As String
  On Error Resume Next
  ThisDrawing.Utility.InitializeUserInput 0, "S J C S J C s j c"
  choice = ThisDrawing.Utility.GetKeyword( _
    "选择区域填充算法 [简单4连通(S)/简单8连通(J)/扫描线4连通(C)] <S>: ")
  If Err.Number <> 0 Then Exit Sub ' Esc 退出
  On Error GoTo 0
  If Len(choice) = 0 Then choice = "S" ' Enter 接受默认
  Dim algo As String
  Select Case UCase $(choice)
    Case "S" : algo = "simple4" ' 简单 4-连通
    Case "J" : algo = "simple8" ' 简单 8-连通
      ' （“8”形近“∞”，故取拼音首字母 J 避免歧义）
    Case "C" : algo = "scanline" ' 扫描线 4-连通
    Case Else
      MsgBox "无效输入 '" & choice & "',请输入 S / J / C 之一。", _
        vbExclamation
      Exit Sub
  End Select
  ' ---- 步骤 D：计算包围盒，绘制单位网格 ----
  Dim xMin As Long, xMax As Long, yMin As Long, yMax As Long
  Dim p1(0 To 2) As Double, p2(0 To 2) As Double
  xMin = xs(1) : xMax = xs(1) : yMin = ys(1) : yMax = ys(1)
  For i = 2 To n
    xMin = MinVal(CDbl(xMin), CDbl(xs(i)))
    xMax = MaxVal(CDbl(xMax), CDbl(xs(i)))
    yMin = MinVal(CDbl(yMin), CDbl(ys(i)))
    yMax = MaxVal(CDbl(yMax), CDbl(ys(i)))
  Next i
  DrawGrid xMin - 1, xMax + 1, yMin - 1, yMax + 1
  ' ---- 绘制多边形边界（蓝色实线）与顶点（绿色圆点），首尾自动闭合 ----
  For i = 1 To n
    j = (i Mod n) + 1
    p1(0) = xs(i) : p1(1) = ys(i) : p1(2) = 0
    p2(0) = xs(j) : p2(1) = ys(j) : p2(2) = 0
    DrawSeg p1, p2, acBlue
    DrawEndpoint p1
  Next i
  ' ---- 步骤 E：调用选定的填充算法 ----
  If algo = "simple4" Then
    FillPolygonSimpleSeed xs, ys, n, seedX, seedY, 4
  ElseIf algo = "simple8" Then
    FillPolygonSimpleSeed xs, ys, n, seedX, seedY, 8
  Else
    FillPolygonScanlineSeed xs, ys, n, seedX, seedY
  End If
End Sub
'================ 2. 射线法：判定像素 (x, y) 是否在多边形内 ================
Function IsInsidePolygon(ByVal x As Double, ByVal y As Double, _
    xs() As Long, ys() As Long, ByVal n As Long) As Boolean
  ' 经典射线法：从 (x, y) 向 +x 方向发水平射线，
  ' 与多边形各边求交，交点奇数 → 内部，偶数 → 外部。
  ' 条件 "(yi > y) <> (yj > y)" 自动跳过水平边，并避免 y 顶点共线重复计数。
  Dim i As Long, j As Long
  Dim xi As Double, yi As Double, xj As Double, yj As Double
  Dim xCross As Double, inside As Boolean
  inside = False
  j = n
  For i = 1 To n
    xi = xs(i) : yi = ys(i)
    xj = xs(j) : yj = ys(j)
    If (yi > y) <> (yj > y) Then
      ' 边跨过 y 所在水平线，计算交点 x
      xCross = xi + (y - yi) * (xj - xi) / (yj - yi)
      If x < xCross Then
        inside = Not inside
      End If
    End If
    j = i
  Next i
  IsInsidePolygon = inside
End Function
'================== 3. 简单种子填充算法（栈式 4/8-连通）==================
Sub FillPolygonSimpleSeed(xs() As Long, ys() As Long, _
    ByVal n As Long, _
    ByVal seedX As Long, ByVal seedY As Long, _
    ByVal connectivity As Long)
  ' 教材 5.5.3 节(2)：
  ' ① 将种子点压入栈
  ' ② 弹出像素，若在多边形内且未填充：标记 + 邻接入栈（4 或 8 方向）
  ' ③ 重复直到栈空
  '
  ' 缺点：每个像素入栈一次，栈空间消耗大；扫描线版本可显著减少栈深度。
  Const STACK_CAP As Long = 100000
  Dim stackX(1 To STACK_CAP) As Long
  Dim stackY(1 To STACK_CAP) As Long
  Dim top As Long, cx As Long, cy As Long
  Dim xMin As Long, xMax As Long, yMin As Long, yMax As Long
  Dim k As Long, nbr As Long
  Dim i As Long
  ' 计算包围盒
  xMin = xs(1) : xMax = xs(1) : yMin = ys(1) : yMax = ys(1)
  For i = 2 To n
    xMin = MinVal(xMin, xs(i)) : xMax = MaxVal(xMax, xs(i))
    yMin = MinVal(yMin, ys(i)) : yMax = MaxVal(yMax, ys(i))
  Next i
  ' filled 标记表（+1 偏移避免负下标）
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
    If cx < xMin Or cx > xMax Or cy < yMin Or cy > yMax Then
      ' 超出包围盒，跳过（射线法对边外像素也会正确判定，但提前剪枝可提速）
    ElseIf IsInsidePolygon(cx, cy, xs, ys, n) Then
      If Not filled(cy - yMin + 1, cx - xMin + 1) Then
        DrawPixel CDbl(cx), CDbl(cy)
        filled(cy - yMin + 1, cx - xMin + 1) = True
        ' 邻接像素入栈（4 或 8 方向）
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
'================= 4. 扫描线种子填充算法（高效栈式 4-连通）=================
Sub FillPolygonScanlineSeed(xs() As Long, ys() As Long, _
    ByVal n As Long, ByVal seedX As Long, ByVal seedY As Long)
  ' 教材 5.5.3 节(3)：以"扫描线段"为栈元素，大幅减少入栈次数。
  ' ① 弹出种子点 (cx, cy)
  ' ② 沿当前扫描线 y 向左右两侧连续填充，得到区间 [xL, xR]
  ' ③ 检查相邻扫描线 y±1：若区间内有"内部且未填充"的像素段，
  ' 仅取每段最左像素作新种子压栈
  ' ④ 重复直到栈空
  '
  ' 与简单种子填充相比：每个种子点对应一段连续像素，因此栈深度
  ' 通常仅为多边形高度级（约 10-100），而非像素总数。
  Const STACK_CAP As Long = 100000
  Dim stackX(1 To STACK_CAP) As Long
  Dim stackY(1 To STACK_CAP) As Long
  Dim top As Long, cx As Long, cy As Long
  Dim xL As Long, xR As Long, nx As Long, ny As Long
  Dim xMin As Long, xMax As Long, yMin As Long, yMax As Long
  Dim i As Long
  ' 计算包围盒
  xMin = xs(1) : xMax = xs(1) : yMin = ys(1) : yMax = ys(1)
  For i = 2 To n
    xMin = MinVal(xMin, xs(i)) : xMax = MaxVal(xMax, xs(i))
    yMin = MinVal(yMin, ys(i)) : yMax = MaxVal(yMax, ys(i))
  Next i
  ' filled 标记表
  Dim filled() As Boolean
  ReDim filled(0 To yMax - yMin + 3, 0 To xMax - xMin + 3)
  top = 0
  PushPoint stackX, stackY, top, seedX, seedY
  Do While PopPoint(stackX, stackY, top, cx, cy)
    If cx < xMin Or cx > xMax Or cy < yMin Or cy > yMax Then
      ' 超出包围盒，跳过
    ElseIf IsInsidePolygon(cx, cy, xs, ys, n) And _
         Not filled(cy - yMin + 1, cx - xMin + 1) Then
      ' 步骤②：沿当前扫描线左右扩展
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
      ' 填充 [xL, xR]
      For i = xL To xR
        DrawPixel CDbl(i), CDbl(cy)
        filled(cy - yMin + 1, i - xMin + 1) = True
      Next i
      ' 步骤③：检查相邻扫描线 y±1（教材只提 4 邻接，故仅 ±1）
      For ny = cy - 1 To cy + 1 Step 2
        nx = xL
        Do While nx <= xR
          ' 跳过"非内部或已填充"的像素
          Do While nx <= xR And _
              ( Not IsInsidePolygon(nx, ny, xs, ys, n) Or _
              filled(ny - yMin + 1, nx - xMin + 1))
            nx = nx + 1
          Loop
          If nx <= xR Then
            ' 找到新种子
            If top < STACK_CAP Then
              PushPoint stackX, stackY, top, nx, ny
            End If
            ' 跳过该已检测段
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
'================== 5. 栈原语（与简单/扫描线种子填充共用）==================
Sub PushPoint(stackX() As Long, stackY() As Long, ByRef top As Long, _
    ByVal x As Long, ByVal y As Long)
  top = top + 1
  stackX(top) = x
  stackY(top) = y
End Sub
Function PopPoint(stackX() As Long, stackY() As Long, _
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
