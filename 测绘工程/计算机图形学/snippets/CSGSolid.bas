' === CSG构造实体几何法: 带圆孔的方板 ===
Public Sub DrawCSGSolid()
  ' 目标: 创建一块方板，中心打一个圆柱孔
  ' CSG树: 最终实体 = 长方体 - 圆柱体

  ' --- 1. 创建长方体 (基本体素A) ---
  Dim boxCenter(0 To 2) As Double
  boxCenter(0) = 0 : boxCenter(1) = 0 : boxCenter(2) = 0
  Dim boxObj As Acad3DSolid
  Set boxObj = ThisDrawing.ModelSpace.AddBox(boxCenter, 20, 15, 3)
  ' 长 20，宽 15，高 3

  ' --- 2. 创建圆柱体 (基本体素B) ---
  Dim cylCenter(0 To 2) As Double
  cylCenter(0) = 0 : cylCenter(1) = 0 : cylCenter(2) = 0
  Dim cylObj As Acad3DSolid
  Set cylObj = ThisDrawing.ModelSpace.AddCylinder(cylCenter, 3, 5)
  ' 半径 3，高 5 (高于板厚 3，确保穿透)

  ' --- 3. 布尔差运算: boxObj - cylObj ---
  ' acSubtraction = 差运算
  ' acUnion = 并运算
  ' acIntersection = 交运算
  boxObj.Boolean acSubtraction, cylObj
  ' 注意: 布尔运算后，cylObj被删除，结果存储在boxObj中

  ThisDrawing.Application.ZoomAll
  MsgBox "CSG实体创建完成: 方板 (20x15x3) 减去圆柱孔 (半径3)" & vbCrLf & _
    "布尔运算: 长方体 - 圆柱体 = 带孔方板"
End Sub
