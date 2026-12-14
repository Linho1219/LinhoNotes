' === 创建三棱柱的多边形表面模型 ===
Public Sub DrawPrismSurfaceModel()
  ' 顶点表：6 个顶点，每 3 个元素依次为一个顶点的 (x,y,z)
  Dim v(0 To 17) As Double
  ' 底面：V1(0,0,0)、V2(10,0,0)、V3(5,8,0)
  v(0) = 0 : v(1) = 0 : v(2) = 0
  v(3) = 10 : v(4) = 0 : v(5) = 0
  v(6) = 5 : v(7) = 8 : v(8) = 0
  ' 顶面：V4(0,0,10)、V5(10,0,10)、V6(5,8,10)
  v(9) = 0 : v(10) = 0 : v(11) = 10
  v(12) = 10 : v(13) = 0 : v(14) = 10
  v(15) = 5 : v(16) = 8 : v(17) = 10

  ' 面表：每个面给出 4 个顶点编号，三角形面重复第 3 个编号
  Call AddFaceByIndex(v, 0, 2, 1, 1) ' F1 底面 (V1,V3,V2)
  Call AddFaceByIndex(v, 3, 4, 5, 5) ' F2 顶面 (V4,V5,V6)
  Call AddFaceByIndex(v, 0, 1, 4, 3) ' F3 前面 (V1,V2,V5,V4)
  Call AddFaceByIndex(v, 1, 2, 5, 4) ' F4 右面 (V2,V3,V6,V5)
  Call AddFaceByIndex(v, 2, 0, 3, 5) ' F5 左面 (V3,V1,V4,V6)

  ThisDrawing.Application.ZoomAll
  MsgBox "三棱柱创建完成!" & vbCrLf & _
    "顶点数 V = 6" & vbCrLf & _
    "边数 E = 9" & vbCrLf & _
    "面数 F = 5" & vbCrLf & _
    "欧拉公式 V - E + F = " & (6 - 9 + 5) & vbCrLf
End Sub

Sub AddFaceByIndex(v() As Double, i1 As Integer, i2 As Integer, _
    i3 As Integer, i4 As Integer)
  Dim p1(0 To 2) As Double, p2(0 To 2) As Double
  Dim p3(0 To 2) As Double, p4(0 To 2) As Double
  Dim b As Integer
  b = i1 * 3 : p1(0) = v(b) : p1(1) = v(b + 1) : p1(2) = v(b + 2)
  b = i2 * 3 : p2(0) = v(b) : p2(1) = v(b + 1) : p2(2) = v(b + 2)
  b = i3 * 3 : p3(0) = v(b) : p3(1) = v(b + 1) : p3(2) = v(b + 2)
  b = i4 * 3 : p4(0) = v(b) : p4(1) = v(b + 1) : p4(2) = v(b + 2)

  ThisDrawing.ModelSpace.Add3DFace p1, p2, p3, p4
End Sub
