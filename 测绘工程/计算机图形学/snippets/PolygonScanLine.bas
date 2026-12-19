Option Explicit

Private Type EdgeInfo
  yMin As Long ' 边的最小 y 值（ET 桶号，即该边加入 AET 的扫描线）
  yMax As Long ' 边的最大 y 值（扫描线到达 ymax 后该边从 AET 删除）
  x As Double ' 边与当前扫描线交点的 x 坐标（初始为较低端点的 x）
  invSlope As Double ' 斜率的倒数 1/k = Δx/Δy
End Type

Public Sub DrawPolygonScanLine()
  Dim xs() As Long, ys() As Long, n As Long
  If Not ReadGridPolygon(xs, ys, n) Then Exit Sub
  ScanLineFillPolygon xs, ys, n
End Sub

Private Sub ScanLineFillPolygon(xs() As Long, ys() As Long, ByVal n As Long)
  Dim edges() As EdgeInfo, edgeCount As Long
  Dim yMin As Long, yMax As Long
  Dim aet() As EdgeInfo, aetCount As Long
  Dim nextEdge As Long, scanY As Long, i As Long, keep As Long
  BuildEdgeTable xs, ys, n, edges, edgeCount, yMin, yMax
  If edgeCount = 0 Then Exit Sub ' 全部为水平边（退化多边形）
  ReDim aet(1 To edgeCount) ' AET 容量上界 = 边数
  aetCount = 0
  nextEdge = 1 ' ET 游标（edges 已按 yMin 升序）
  For scanY = yMin To yMax - 1
    Do While nextEdge <= edgeCount
      If edges(nextEdge).yMin = scanY Then
        aetCount = aetCount + 1
        aet(aetCount) = edges(nextEdge)
        nextEdge = nextEdge + 1
      Else
        Exit Do
      End If
    Loop
    ' 下端点计入，上端点不计入
    keep = 0
    For i = 1 To aetCount
      If scanY < aet(i).yMax Then
        keep = keep + 1
        aet(keep) = aet(i)
      End If
    Next i
    aetCount = keep
    If aetCount > 0 Then
      SortAETByX aet, aetCount
      For i = 1 To aetCount Step 2
        If i + 1 <= aetCount Then
          FillSpan scanY, aet(i).x, aet(i + 1).x
        End If
      Next i
      For i = 1 To aetCount
        aet(i).x = aet(i).x + aet(i).invSlope
      Next i
    End If
  Next scanY
End Sub

Private Sub FillSpan(ByVal scanY As Long, _
    ByVal xLeft As Double, ByVal xRight As Double)
  Dim xa As Long, xb As Long, i As Long
  ' 交点递推会有舍入误差，取整时仍按左闭右开处理
  Const eps As Double = 0.000000001
  xa = -Int(-xLeft + eps)
  xb = -Int(-xRight + eps) - 1
  For i = xa To xb
    DrawPixel CDbl(i), CDbl(scanY)
  Next i
End Sub

Private Sub BuildEdgeTable(xs() As Long, ys() As Long, ByVal n As Long, _
    edges() As EdgeInfo, ByRef edgeCount As Long, _
    ByRef yMin As Long, ByRef yMax As Long)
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
    yMin = MinVal(yMin, ys(i))
    yMax = MaxVal(yMax, ys(i))
  Next i
  ' 边表按下端点的 y 坐标升序排列
  For i = 1 To edgeCount - 1
    For j = 1 To edgeCount - i
      If edges(j).yMin > edges(j + 1).yMin Then
        tmp = edges(j) : edges(j) = edges(j + 1) : edges(j + 1) = tmp
      End If
    Next j
  Next i
End Sub

Private Sub SortAETByX(aet() As EdgeInfo, ByVal aetCount As Long)
  Dim i As Long, j As Long, tmp As EdgeInfo
  For i = 1 To aetCount - 1
    For j = 1 To aetCount - i
      If aet(j).x > aet(j + 1).x Then
        tmp = aet(j) : aet(j) = aet(j + 1) : aet(j + 1) = tmp
      End If
    Next j
  Next i
End Sub
