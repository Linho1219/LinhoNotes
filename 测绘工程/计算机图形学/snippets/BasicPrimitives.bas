' === 创建基本图元示例 ===
Public Sub DrawBasicPrimitives()
  Dim pt(0 To 2) As Double
  Dim i As Integer

  ' 1. 创建点 (Point)
  pt(0) = 0 : pt(1) = 0 : pt(2) = 0
  Dim pointObj As AcadPoint
  Set pointObj = ThisDrawing.ModelSpace.AddPoint(pt)

  ' 2. 创建直线 (Line)
  Dim pt1(0 To 2) As Double, pt2(0 To 2) As Double
  pt1(0) = 0 : pt1(1) = 0 : pt1(2) = 0
  pt2(0) = 10 : pt2(1) = 5 : pt2(2) = 0
  Dim lineObj As AcadLine
  Set lineObj = ThisDrawing.ModelSpace.AddLine(pt1, pt2)

  ' 3. 创建多边形 (LightWeightPolyline)
  Dim pts(0 To 9) As Double
  ' 三角形：(0，0) -> (5，0) -> (2.5，4.33) -> 闭合
  pts(0) = 0 : pts(1) = 0
  pts(2) = 5 : pts(3) = 0
  pts(4) = 2.5 : pts(5) = 4.33
  pts(6) = 0 : pts(7) = 0 ' 闭合
  Dim plineObj As AcadLWPolyline
  Set plineObj = ThisDrawing.ModelSpace.AddLightWeightPolyline(pts)
  plineObj.Closed = True

  ' 4. 创建三维面 (3DFace)
  Dim face1(0 To 2) As Double, face2(0 To 2) As Double, _
    face3(0 To 2) As Double, face4(0 To 2) As Double
  ' 四边形面：4个顶点
  face1(0) = 0 : face1(1) = 0 : face1(2) = 0
  face2(0) = 5 : face2(1) = 0 : face2(2) = 0
  face3(0) = 5 : face3(1) = 5 : face3(2) = 0
  face4(0) = 0 : face4(1) = 5 : face4(2) = 0

  Dim faceObj As Acad3DFace
  Set faceObj = ThisDrawing.ModelSpace.Add3DFace( _
    face1, face2, face3, face4)

  ThisDrawing.Application.ZoomAll
  MsgBox "基本图元创建完成：1个点，1条线，1个多边形，1个三维面"
End Sub
