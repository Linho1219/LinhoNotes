Sub DrawSweepSolid1()
  ' --- 1. 平移扫描：创建 L 形拉伸实体 ---
  ' 定义 L 形截面 (多段线)
  Dim lPts(0 To 11) As Double
  lPts(0) = 0: lPts(1) = 0
  lPts(2) = 10: lPts(3) = 0
  lPts(4) = 10: lPts(5) = 3
  lPts(6) = 3: lPts(7) = 3
  lPts(8) = 3: lPts(9) = 10
  lPts(10) = 0: lPts(11) = 10

  Dim lProfile(0 To 0) As AcadLWPolyline
  Set lProfile(0) = ThisDrawing.ModelSpace.AddLightWeightPolyline(lPts)
  lProfile(0).Closed = True
  Dim regionObj As Variant
  regionObj = ThisDrawing.ModelSpace.AddRegion(lProfile)

  ' 拉伸高度 15，锥角 0deg
  Dim extrudedSolid As Acad3DSolid
  Set extrudedSolid = ThisDrawing.ModelSpace.AddExtrudedSolid( _
    regionObj(0), 15, 0)

  ThisDrawing.Application.ZoomAll
  MsgBox "L 形拉伸体创建完成"
End Sub

Sub DrawSweepSolid2()
  ' --- 2. 旋转扫描：创建花瓶形旋转体 ---
  ' 定义旋转截面(多段线近似花瓶轮廓)
  Dim rPts(0 To 13) As Double
  rPts(0) = 0: rPts(1) = 0  ' 底部中心
  rPts(2) = 3: rPts(3) = 0  ' 底部边缘
  rPts(4) = 3.5: rPts(5) = 2  ' 下腹
  rPts(6) = 2.5: rPts(7) = 5  ' 收腰
  rPts(8) = 3: rPts(9) = 8 ' 上腹
  rPts(10) = 2: rPts(11) = 10 ' 瓶口
  rPts(12) = 0: rPts(13) = 10  ' 瓶口中心

  Dim rProfile(0 To 0) As AcadLWPolyline
  Set rProfile(0) = ThisDrawing.ModelSpace.AddLightWeightPolyline(rPts)
  rProfile(0).Closed = True

  Dim regionObj As Variant
  regionObj = ThisDrawing.ModelSpace.AddRegion(rProfile)

  ' 旋转轴：Y轴，起点 (0,0,0)，方向 (0,1,0)
  Dim axisPt(0 To 2) As Double
  Dim axisDir(0 To 2) As Double
  axisPt(0) = 0: axisPt(1) = 0: axisPt(2) = 0
  axisDir(0) = 0: axisDir(1) = 1: axisDir(2) = 0

  ' 旋转角度：2*PI (360deg)
  Dim revolvedSolid As Acad3DSolid
  Dim PI As Double ' AutoCAD VBA 没有内置的 PI 常量，需要自己定义
  PI = 4 * Atn(1)
  Set revolvedSolid = ThisDrawing.ModelSpace.AddRevolvedSolid( _
    regionObj(0), axisPt, axisDir, 2 * PI)

  ThisDrawing.Application.ZoomAll
  MsgBox "花瓶旋转体创建完成"
End Sub
