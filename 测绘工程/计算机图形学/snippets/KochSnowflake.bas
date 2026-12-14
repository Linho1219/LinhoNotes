Const PI As Double = 3.141592653589793

' === 科赫雪花生成 ===
Public Sub DrawKochSnowflake()
  Dim depth As Integer
  depth = 4 ' 迭代深度，3*4^4=768 条线段

  ' 初始正三角形：3个顶点按逆时针排列，使凸起一律朝外
  Dim L As Double, H As Double
  L = 10
  H = L * Sqr(3) / 2
  Dim v1(0 To 2) As Double, v2(0 To 2) As Double, v3(0 To 2) As Double
  v1(0) = 0 : v1(1) = 0 : v1(2) = 0
  v2(0) = L : v2(1) = 0 : v2(2) = 0
  v3(0) = L / 2 : v3(1) = H : v3(2) = 0

  ' 三条边分别递归 (V1->V2、V2->V3、V3->V1)，首尾相接自动闭合
  KochRecursive v1, v2, depth
  KochRecursive v2, v3, depth
  KochRecursive v3, v1, depth

  ThisDrawing.Application.ZoomAll
  MsgBox "Koch雪花生成完成!" & vbCrLf & _
    "迭代深度 = " & depth & vbCrLf & _
    "线段总数 = " & (3 * 4 ^ depth) & vbCrLf & _
    "周长 = " & Round(3 * L * (4 / 3) ^ depth, 4)
End Sub

Sub KochRecursive(p1() As Double, p2() As Double, _
    ByVal depth As Integer)
  If depth = 0 Then
    ' 递归终止：绘制当前线段
    ThisDrawing.ModelSpace.AddLine p1, p2
    Exit Sub
  End If

  ' 三等分点 pa、pb
  Dim dx As Double, dy As Double
  dx = (p2(0) - p1(0)) / 3
  dy = (p2(1) - p1(1)) / 3
  Dim pa(0 To 2) As Double, pb(0 To 2) As Double
  pa(0) = p1(0) + dx : pa(1) = p1(1) + dy : pa(2) = 0
  pb(0) = p1(0) + 2 * dx : pb(1) = p1(1) + 2 * dy : pb(2) = 0

  ' pc：向量 (dx,dy) 顺时针旋转 60deg 后加到 pa 上
  ' 顶点按逆时针排列，顺时针旋转即为朝外凸起
  Dim cs As Double, sn As Double
  cs = Cos(PI / 3)
  sn = Sin(PI / 3)
  Dim pc(0 To 2) As Double
  pc(0) = pa(0) + dx * cs + dy * sn
  pc(1) = pa(1) - dx * sn + dy * cs
  pc(2) = 0

  ' 递归生成4段
  KochRecursive p1, pa, depth - 1
  KochRecursive pa, pc, depth - 1
  KochRecursive pc, pb, depth - 1
  KochRecursive pb, p2, depth - 1
End Sub
