Option Explicit

Private Const StepsPerSpan As Long = 30
Private Const Eps As Double = 0.000000001

Public Sub DemoAkima()
  DemoContours True, False
End Sub

Public Sub DemoQuadratic()
  DemoContours False, True
End Sub

Public Sub DemoBoth()
  DemoContours True, True
End Sub

' 绘制示例曲线
Public Sub DemoContours(ByVal useAkima As Boolean, ByVal useQuadratic As Boolean)
  Dim x() As Double, y() As Double, p As Variant, i As Long
  p = Array(0, 0, 4, 4, 8, 2, 12, 8, 16, 6, 20, 10)
  ReDim x(0 To 5) : ReDim y(0 To 5)
  For i = 0 To 5
    x(i) = p(2 * i) : y(i) = p(2 * i + 1)
  Next i
  DrawContour x, y, 6, 257, False, useAkima, useQuadratic
  ThisDrawing.Application.ZoomExtents
End Sub

' 曲线绘制入口
Public Sub DrawContour(x() As Double, y() As Double, ByVal count As Long, _
    ByVal z As Double, ByVal isClosed As Boolean, ByVal useAkima As Boolean, _
    ByVal useQuadratic As Boolean)
  Dim ex() As Double, ey() As Double, h() As Double, n As Long, i As Long
  Dim pt(0 To 2) As Double, circleObj As AcadCircle, layerObj As AcadLayer
  ReDim ex(0 To count + 3) : ReDim ey(0 To count + 3)
  ' 实点从下标 2 开始，左右各留两个位置
  For i = 0 To count - 1
    If n = 0 Or Abs(x(i) - ex(n + 1)) + Abs(y(i) - ey(n + 1)) > Eps Then
      ex(n + 2) = x(i) : ey(n + 2) = y(i)
      n = n + 1
    End If
  Next i
  If n > 1 And Abs(ex(2) - ex(n + 1)) + Abs(ey(2) - ey(n + 1)) <= Eps Then
    isClosed = True
    n = n - 1
  End If
  If n < 2 Or (isClosed And n < 3) Then Err.Raise 5, , "去重后有效点数不足"

  ExtendAxis ex, n, isClosed
  ExtendAxis ey, n, isClosed
  ReDim h(1 To n + 1)
  For i = 1 To n + 1
    h(i) = Sqr((ex(i + 1) - ex(i)) ^ 2 + (ey(i + 1) - ey(i)) ^ 2)
  Next i

  Set layerObj = ContourLayer("ContourPoints")
  pt(2) = z
  For i = 2 To n + 1
    pt(0) = ex(i) : pt(1) = ey(i)
    Set circleObj = ThisDrawing.ModelSpace.AddCircle(pt, 0.15)
    circleObj.Layer = layerObj.Name
    circleObj.Color = acRed
  Next i
  If useAkima Then PlotFit ex, ey, h, n, z, isClosed, True
  If useQuadratic Then PlotFit ex, ey, h, n, z, isClosed, False
End Sub

Private Function ContourLayer(ByVal layerName As String) As AcadLayer
  Dim lyr As AcadLayer
  On Error Resume Next
  Set lyr = ThisDrawing.Layers.Item(layerName)
  On Error GoTo 0
  If lyr Is Nothing Then Set lyr = ThisDrawing.Layers.Add(layerName)
  Set ContourLayer = lyr
End Function

' 末端补点
Private Sub ExtendAxis(v() As Double, ByVal n As Long, ByVal isClosed As Boolean)
  If isClosed Then
    v(0) = v(n) : v(1) = v(n + 1)
    v(n + 2) = v(2) : v(n + 3) = v(3)
  ElseIf n = 2 Then
    v(1) = 2 * v(2) - v(3) : v(0) = 2 * v(1) - v(2)
    v(4) = 2 * v(3) - v(2) : v(5) = 2 * v(4) - v(3)
  Else
    v(1) = 3 * (v(2) - v(3)) + v(4)
    v(0) = 3 * (v(1) - v(2)) + v(3)
    v(n + 2) = 3 * (v(n + 1) - v(n)) + v(n - 1)
    v(n + 3) = 3 * (v(n + 2) - v(n + 1)) + v(n)
  End If
End Sub

' 插值并绘制曲线
Private Sub PlotFit(x() As Double, y() As Double, h() As Double, ByVal n As Long, _
    ByVal z As Double, ByVal isClosed As Boolean, ByVal useAkima As Boolean)
  Dim spans As Long, total As Long, xy() As Double
  Dim pl As AcadLWPolyline, layerObj As AcadLayer
  spans = n - 1
  If isClosed Then spans = n
  total = spans * StepsPerSpan
  If Not isClosed Then total = total + 1
  ReDim xy(0 To 2 * total - 1)
  If useAkima Then
    SampleAxisAkima x, h, n, isClosed, xy, 0
    SampleAxisAkima y, h, n, isClosed, xy, 1
  Else
    SampleAxisQuadratic x, h, n, isClosed, xy, 0
    SampleAxisQuadratic y, h, n, isClosed, xy, 1
  End If
  Set layerObj = ContourLayer(IIf(useAkima, "FivePoints", "Quadratic"))
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(xy)
  pl.Layer = layerObj.Name
  pl.Color = IIf(useAkima, acCyan, acYellow)
  pl.Elevation = z
  pl.Closed = isClosed
  pl.Update
End Sub

' 五点导数加权计算
Private Function FivePointSlope(v() As Double, ByVal i As Long) As Double
  Dim s0 As Double, s1 As Double, s2 As Double, s3 As Double
  Dim wL As Double, wR As Double
  s0 = v(i - 1) - v(i - 2) : s1 = v(i) - v(i - 1)
  s2 = v(i + 1) - v(i) : s3 = v(i + 2) - v(i + 1)
  wL = Abs(s3 - s2) : wR = Abs(s1 - s0)
  If wL + wR < 1E-12 Then
    FivePointSlope = (s1 + s2) / 2
  Else
    FivePointSlope = (wL * s1 + wR * s2) / (wL + wR)
  End If
End Function

' 五点光滑插值算法核心
Private Sub SampleAxisAkima(v() As Double, h() As Double, ByVal n As Long, _
    ByVal isClosed As Boolean, xy() As Double, ByVal axis As Long)
  Dim d() As Double, i As Long, k As Long, last As Long, idx As Long
  Dim delta As Double, u As Double, w As Double, c2 As Double, c3 As Double
  ReDim d(2 To n + 2)
  For i = 2 To n + 1
    d(i) = FivePointSlope(v, i)
  Next i
  last = n
  If isClosed Then
    last = n + 1
    d(n + 2) = d(2)
  End If

  idx = axis
  For i = 2 To last
    delta = v(i + 1) - v(i)
    c2 = 3 * delta - 2 * d(i) - d(i + 1)
    c3 = d(i) + d(i + 1) - 2 * delta
    For k = 0 To StepsPerSpan - 1
      u = k / StepsPerSpan
      xy(idx) = v(i) + u * (d(i) + u * (c2 + u * c3))
      idx = idx + 2
    Next k
  Next i
  If Not isClosed Then xy(idx) = v(n + 1)
End Sub

' 二阶差商
Private Function SecondDiff(v() As Double, h() As Double, ByVal i As Long) As Double
  Dim a As Double, b As Double
  a = h(i - 1) : b = h(i)
  If a <= Eps Or b <= Eps Then Exit Function ' 外推点重合时退化为直线
  SecondDiff = ((v(i + 1) - v(i)) / b - (v(i) - v(i - 1)) / a) / (a + b)
End Function

' 二次加权插值算法核心
Private Sub SampleAxisQuadratic(v() As Double, h() As Double, ByVal n As Long, _
    ByVal isClosed As Boolean, xy() As Double, ByVal axis As Long)
  Dim d() As Double, i As Long, k As Long, last As Long, idx As Long
  Dim delta As Double, u As Double, w As Double, c2 As Double, c3 As Double
  ReDim d(2 To n + 2)
  For i = 2 To n + 1
    d(i) = SecondDiff(v, h, i)
  Next i
  last = n
  If isClosed Then
    last = n + 1
    d(n + 2) = d(2)
  End If

  idx = axis
  For i = 2 To last
    delta = v(i + 1) - v(i)
    For k = 0 To StepsPerSpan - 1
      u = k / StepsPerSpan
      w = u * u * (3 - 2 * u)
      xy(idx) = v(i) + u * delta + h(i) ^ 2 * u * (u - 1) * _
        ((1 - w) * d(i) + w * d(i + 1))
      idx = idx + 2
    Next k
  Next i
  If Not isClosed Then xy(idx) = v(n + 1)
End Sub
