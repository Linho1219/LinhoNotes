Option Explicit
' 在模块中定义边信息：边表 ET 与活动边表 AET 的公共元素类型
Public Type EdgeInfo
yMin As Long ' 边的最小 y 值（ET 桶号，即该边加入 AET 的扫描线）
yMax As Long ' 边的最大 y 值（扫描线到达 ymax 后该边从 AET 删除）
x As Double ' 边与当前扫描线交点的 x 坐标（初始为较低端点的 x）
invSlope As Double ' 斜率的倒数 1/k = Δx/Δy
End Type
'================== 1. 程序入口宏 ==================
Sub DrawPolygonScanLine()
  Dim xsD() As Double, ysD() As Double
  Dim xs() As Long, ys() As Long
  Dim n As Long, i As Long, j As Long
  ' ---- 通用取点函数输入多边形顶点（≥4 个，整数网格）----
  If Not GetPointsByUserInput(xsD, ysD, n, 4, "多边形顶点") Then Exit Sub
  ' ---- Double → Long 转换：第 5 章算法均采用整数网格坐标 ----
  ' （VBA 不允许把 Double 数组直接传给 Long 数组参数；
  ' 函数默认 snapGrid=True，坐标已四舍五入到整数，转换无精度损失）
  ReDim xs(1 To n) : ReDim ys(1 To n)
  For i = 1 To n
    xs(i) = CLng(xsD(i)) : ys(i) = CLng(ysD(i))
  Next i
  ' ---- 计算多边形包围盒，绘制单位网格 ----
  Dim xMin As Long, xMax As Long, yMin As Long, yMax As Long
  xMin = xs(1) : xMax = xs(1) : yMin = ys(1) : yMax = ys(1)
  For i = 2 To n
    xMin = MinVal(CDbl(xMin), xsD(i))
    xMax = MaxVal(CDbl(xMax), xsD(i))
    yMin = MinVal(CDbl(yMin), ysD(i))
    yMax = MaxVal(CDbl(yMax), ysD(i))
  Next i
  DrawGrid xMin - 1, xMax + 1, yMin - 1, yMax + 1
  ' ---- 绘制多边形边界（蓝色实线）与顶点（绿色圆点），首尾自动闭合 ----
  Dim p1(0 To 2) As Double, p2(0 To 2) As Double
  For i = 1 To n
    j = (i Mod n) + 1 ' 下一个顶点，i = n 时回到 1（闭合）
    p1(0) = xs(i) : p1(1) = ys(i) : p1(2) = 0
    p2(0) = xs(j) : p2(1) = ys(j) : p2(2) = 0
    DrawSeg p1, p2, acBlue
    DrawEndpoint p1
  Next i
  ' ---- 调用扫描线填充核心算法，填充多边形内部像素（红点）----
  ScanLineFillPolygon xs, ys, n
End Sub
'================== 2. 扫描线填充核心算法 ==================
Sub ScanLineFillPolygon(xs() As Long, ys() As Long, ByVal n As Long)
  Dim edges() As EdgeInfo, edgeCount As Long
  Dim yMin As Long, yMax As Long
  Dim aet() As EdgeInfo, aetCount As Long
  Dim nextEdge As Long, scanY As Long, i As Long, keep As Long
  ' ---- 步骤①：构建边表 ET（剔除水平边，按 ymin 升序模拟桶结构）----
  BuildEdgeTable xs, ys, n, edges, edgeCount, yMin, yMax
  If edgeCount = 0 Then Exit Sub ' 全部为水平边（退化多边形）
  ' ---- 步骤②：初始化活动边表 AET 为空 ----
  ReDim aet(1 To edgeCount) ' AET 容量上界 = 边数
  aetCount = 0
  nextEdge = 1 ' ET 游标（edges 已按 yMin 升序）
  ' ---- 步骤③④：从最低扫描线开始，逐条向上扫描 ----
  For scanY = yMin To yMax - 1
    ' (a) 将 ET 中 ymin = scanY 的边加入 AET
    Do While nextEdge <= edgeCount
      If edges(nextEdge).yMin = scanY Then
        aetCount = aetCount + 1
        aet(aetCount) = edges(nextEdge)
        nextEdge = nextEdge + 1
      Else
        Exit Do
      End If
    Loop
    ' (b) 将 AET 中 y ≥ ymax 的边删除（半开区间 [ymin, ymax) 约定，
    ' 自动完成顶点交点计数：极大点 0 个、极小点 2 个、平庸点 1 个）
    keep = 0
    For i = 1 To aetCount
      If scanY < aet(i).yMax Then
        keep = keep + 1
        aet(keep) = aet(i)
      End If
    Next i
    aetCount = keep
    If aetCount > 0 Then
      ' (c) 将 AET 中的边按交点 x 从小到大排序
      SortAETByX aet, aetCount
      ' (d) 交点按"奇数-偶数"序号配对，填充每对交点之间的像素
      For i = 1 To aetCount Step 2
        If i + 1 <= aetCount Then
          FillSpan scanY, aet(i).x, aet(i + 1).x
        End If
      Next i
      ' (e) 将 AET 中每条边的 x 加上 1/k，为下一条扫描线做准备
      For i = 1 To aetCount
        aet(i).x = aet(i).x + aet(i).invSlope
      Next i
    End If
  Next scanY
End Sub
'================== 3. 填充单条扫描线上的像素区间 ==================
Sub FillSpan(ByVal scanY As Long, _
    ByVal xLeft As Double, ByVal xRight As Double)
  ' 一对"奇-偶"交点 (xLeft, xRight) 之间的像素属于多边形内部。
  ' 像素中心约定：填充整数 x 满足 xLeft ≤ x ≤ xRight，
  ' 即从 Ceil(xLeft) 到 Floor(xRight)，保证填充不越出交点区间。
  Dim xa As Long, xb As Long, i As Long
  xa = - Int( - xLeft) ' 向上取整 Ceil(xLeft)
  xb = Int(xRight) ' 向下取整 Floor(xRight)
  For i = xa To xb
    DrawPixel CDbl(i), CDbl(scanY)
  Next i
End Sub
'================== 4. 构建边表 ET ==================
Sub BuildEdgeTable(xs() As Long, ys() As Long, ByVal n As Long, _
    edges() As EdgeInfo, ByRef edgeCount As Long, _
    ByRef yMin As Long, ByRef yMax As Long)
  ' 遍历多边形的所有边（含闭合边），剔除水平边；
  ' 其余每条边记录 (ymin, ymax, 较低端点 x, 1/k)。
  ' 最后按 yMin 升序排序，模拟 ET 按 ymin 从小到大的桶结构
  ' （yMin 相同的边视作同一桶，扫描线到达 ymin 时整桶加入 AET）。
  Dim i As Long, j As Long, tmp As EdgeInfo
  ReDim edges(1 To n) ' 最多 n 条边
  edgeCount = 0
  yMin = ys(1) : yMax = ys(1)
  For i = 1 To n
    j = (i Mod n) + 1 ' 下一个顶点（首尾闭合）
    If ys(i) <> ys(j) Then ' 剔除水平边
      edgeCount = edgeCount + 1
      If ys(i) < ys(j) Then ' 顶点 i 是较低端点
        edges(edgeCount).yMin = ys(i)
        edges(edgeCount).yMax = ys(j)
        edges(edgeCount).x = xs(i)
        edges(edgeCount).invSlope = (xs(j) - xs(i)) / (ys(j) - ys(i))
      Else ' 顶点 j 是较低端点
        edges(edgeCount).yMin = ys(j)
        edges(edgeCount).yMax = ys(i)
        edges(edgeCount).x = xs(j)
        edges(edgeCount).invSlope = (xs(i) - xs(j)) / (ys(i) - ys(j))
      End If
    End If
    ' 顺便更新多边形包围盒
    yMin = MinVal(yMin, ys(i))
    yMax = MaxVal(yMax, ys(i))
  Next i
  ' 按 yMin 升序冒泡排序（稳定排序），得到"桶号"递增的边表
  For i = 1 To edgeCount - 1
    For j = 1 To edgeCount - i
      If edges(j).yMin > edges(j + 1).yMin Then
        tmp = edges(j) : edges(j) = edges(j + 1) : edges(j + 1) = tmp
      End If
    Next j
  Next i
End Sub
'================== 5. 活动边表按交点 x 排序 ==================
Sub SortAETByX(aet() As EdgeInfo, ByVal aetCount As Long)
  ' 冒泡排序（稳定）：将 AET 的前 aetCount 条边按当前交点 x 升序排列，
  ' 排序后 AET 中各边的 x 即该扫描线上从小到大的交点序列。
  Dim i As Long, j As Long, tmp As EdgeInfo
  For i = 1 To aetCount - 1
    For j = 1 To aetCount - i
      If aet(j).x > aet(j + 1).x Then
        tmp = aet(j) : aet(j) = aet(j + 1) : aet(j + 1) = tmp
      End If
    Next j
  Next i
End Sub
