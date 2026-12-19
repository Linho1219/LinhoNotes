Option Explicit

Public Sub DrawCSGSolid()

  Dim boxCenter(0 To 2) As Double
  boxCenter(0) = 0 : boxCenter(1) = 0 : boxCenter(2) = 0
  Dim boxObj As Acad3DSolid
  Set boxObj = ThisDrawing.ModelSpace.AddBox(boxCenter, 20, 15, 3)

  Dim cylCenter(0 To 2) As Double
  cylCenter(0) = 0 : cylCenter(1) = 0 : cylCenter(2) = 0
  Dim cylObj As Acad3DSolid
  Set cylObj = ThisDrawing.ModelSpace.AddCylinder(cylCenter, 3, 5)

  ' 圆柱高度大于板厚，差集保存在 boxObj 中
  boxObj.Boolean acSubtraction, cylObj

  ThisDrawing.Application.ZoomAll
  MsgBox "CSG实体创建完成: 方板 (20x15x3) 减去圆柱孔 (半径3)" & vbCrLf & _
    "布尔运算: 长方体 - 圆柱体 = 带孔方板"
End Sub
