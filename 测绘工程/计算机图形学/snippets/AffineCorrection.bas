Option Explicit

Private Const FIT_COUNT As Long = 6
Private Const MAP_SCALE As Double = 2000
Private Const CONTROL_PATH As String = ""
Private Const FEATURE_PATH As String = ""

Private Type ControlPair
  id As String
  x As Double
  y As Double
  targetX As Double
  targetY As Double
End Type

Private Type Affine
  a0 As Double
  a1 As Double
  a2 As Double
  b0 As Double
  b1 As Double
  b2 As Double
End Type

Public Sub CorrectScannedMap()
  Dim pts() As ControlPair, m As Affine, rows As Variant, fields As Variant, i As Long
  On Error GoTo Failed
  rows = ReadRows(CONTROL_PATH, SampleControls())
  ReDim pts(1 To CLng(rows(0)))
  For i = 1 To UBound(pts)
    fields = Split(rows(i), ",")
    pts(i).id = fields(0)
    pts(i).x = CDbl(fields(1)): pts(i).y = CDbl(fields(2))
    pts(i).targetX = CDbl(fields(3)): pts(i).targetY = CDbl(fields(4))
  Next i

  FitAffine pts, FIT_COUNT, m
  Debug.Print "a0, a1, a2", m.a0, m.a1, m.a2
  Debug.Print "b0, b1, b2", m.b0, m.b1, m.b2
  ReportPoints pts, m, 1, FIT_COUNT, FIT_COUNT - 3, "解算点"
  If UBound(pts) > FIT_COUNT Then
    ReportPoints pts, m, FIT_COUNT + 1, UBound(pts), UBound(pts) - FIT_COUNT, "检核点"
  End If
  rows = ReadRows(FEATURE_PATH, SampleFeatures())
  DrawFeatures rows, m
  ThisDrawing.Application.ZoomExtents
  Exit Sub
Failed:
  MsgBox Err.Description, vbExclamation
End Sub

Private Function ReadRows(ByVal filePath As String, ByVal sample As String) As Variant
  Dim f As Integer, data As String
  If Len(filePath) = 0 Then
    ReadRows = Split(sample, "|")
    Exit Function
  End If
  f = FreeFile
  Open filePath For Input As #f
  data = Input$(LOF(f), #f)
  Close #f
  ReadRows = Split(Replace(data, vbCr, ""), vbLf)
End Function

Private Sub FitAffine(p() As ControlPair, ByVal n As Long, ByRef m As Affine)
  Dim i As Long, x0 As Double, y0 As Double, u0 As Double, v0 As Double
  Dim x As Double, y As Double, u As Double, v As Double
  Dim xx As Double, yy As Double, xy As Double, det As Double
  Dim xu As Double, yu As Double, xv As Double, yv As Double
  If n < 3 Or n > UBound(p) Then Err.Raise 5, , "解算点数量有误"
  For i = 1 To n
    x0 = x0 + p(i).x: y0 = y0 + p(i).y
    u0 = u0 + p(i).targetX: v0 = v0 + p(i).targetY
  Next i
  x0 = x0 / n: y0 = y0 / n
  u0 = u0 / n: v0 = v0 / n

  ' 坐标重心化后，两组法方程共用同一个 2×2 系数矩阵
  For i = 1 To n
    x = p(i).x - x0: y = p(i).y - y0
    u = p(i).targetX - u0: v = p(i).targetY - v0
    xx = xx + x * x: yy = yy + y * y: xy = xy + x * y
    xu = xu + x * u: yu = yu + y * u
    xv = xv + x * v: yv = yv + y * v
  Next i
  det = xx * yy - xy * xy
  If det <= 1E-12 * xx * yy Then Err.Raise 5, , "解算点共线或近似共线"
  m.a1 = (yy * xu - xy * yu) / det
  m.a2 = (xx * yu - xy * xu) / det
  m.b1 = (yy * xv - xy * yv) / det
  m.b2 = (xx * yv - xy * xv) / det
  m.a0 = u0 - m.a1 * x0 - m.a2 * y0
  m.b0 = v0 - m.b1 * x0 - m.b2 * y0
End Sub

Private Sub ApplyAffine(m As Affine, ByVal x As Double, ByVal y As Double, _
    ByRef u As Double, ByRef v As Double)
  u = m.a0 + m.a1 * x + m.a2 * y
  v = m.b0 + m.b1 * x + m.b2 * y
End Sub

Private Sub ReportPoints(p() As ControlPair, m As Affine, ByVal first As Long, _
    ByVal last As Long, ByVal dof As Long, ByVal title As String)
  Dim i As Long, u As Double, v As Double, dx As Double, dy As Double
  Dim sx As Double, sy As Double
  Debug.Print title, "dX (mm)", "dY (mm)", "dP (mm)"
  For i = first To last
    ApplyAffine m, p(i).x, p(i).y, u, v
    dx = (u - p(i).targetX) * 1000 / MAP_SCALE
    dy = (v - p(i).targetY) * 1000 / MAP_SCALE
    Debug.Print p(i).id, Round(dx, 4), Round(dy, 4), Round(Sqr(dx * dx + dy * dy), 4)
    sx = sx + dx * dx: sy = sy + dy * dy
  Next i
  If dof > 0 Then
    Debug.Print "中误差", Round(Sqr(sx / dof), 4), Round(Sqr(sy / dof), 4), _
        Round(Sqr((sx + sy) / dof), 4)
  End If
End Sub

Private Sub DrawFeatures(ByVal rows As Variant, m As Affine)
  Dim i As Long, j As Long, k As Long, n As Long, closed As Boolean
  Dim header As Variant, coords As Variant, colors As Variant
  Dim src() As Double, dst() As Double, u As Double, v As Double
  colors = Array(acWhite, acRed, acCyan, acMagenta, acBlue, acGreen, acYellow)
  k = 1
  For i = 0 To CLng(rows(0)) - 1
    header = Split(rows(k), ","): k = k + 1
    closed = (UCase$(Trim$(header(1))) = "CLOSE")
    n = CLng(header(2))
    ReDim src(0 To 2 * n - 1), dst(0 To 2 * n - 1)
    For j = 0 To 2 * n - 1 Step 2
      coords = Split(rows(k), ","): k = k + 1
      src(j) = CDbl(coords(0)): src(j + 1) = CDbl(coords(1))
      ApplyAffine m, src(j), src(j + 1), u, v
      ' 统一到图上毫米，便于两套图形叠加
      dst(j) = u * 1000 / MAP_SCALE: dst(j + 1) = v * 1000 / MAP_SCALE
    Next j
    AddFeature src, closed, "HW4_BEFORE", 9
    AddFeature dst, closed, "HW4_AFTER_" & header(0), colors(i Mod (UBound(colors) + 1))
  Next i
End Sub

Private Sub AddFeature(xy() As Double, ByVal closed As Boolean, _
    ByVal layerName As String, ByVal colorIndex As Long)
  Dim lyr As AcadLayer, pl As AcadLWPolyline
  On Error Resume Next
  Set lyr = ThisDrawing.Layers.Item(layerName)
  On Error GoTo 0
  If lyr Is Nothing Then
    Set lyr = ThisDrawing.Layers.Add(layerName)
    lyr.Color = colorIndex
  End If
  Set pl = ThisDrawing.ModelSpace.AddLightWeightPolyline(xy)
  pl.Closed = closed
  pl.Layer = lyr.Name
  pl.Color = acByLayer
End Sub

Private Function SampleControls() As String
  SampleControls = "8|K1,0.668,-0.135,0.0,0.0|K2,506.286,-2.197,1000.0,0.0|K3,508.037,492.925,1000.0,1000.0|K4,2.223,495.075,0.0,1000.0|" & _
      "K5,102.945,395.661,200.0,800.0|K6,405.726,97.325,800.0,200.0|K7,406.812,394.406,800.0,800.0|" & _
      "K8,101.849,98.307,200.0,200.0"
End Function

Private Function SampleFeatures() As String
  Dim s As String
  s = "7|"
  s = s & "TK,CLOSE,4|0.420,-0.360|506.520,-2.260|508.220,493.140|2.120,495.040|"
  s = s & "DL,OPEN,25|31.152,106.220|49.761,121.407|68.365,134.897|86.962,146.368|105.551,155.653|124.132,162.750|" & _
      "142.707,167.827|161.276,171.203|179.840,173.322|198.402,174.709|216.964,175.921|235.526,177.498|" & _
      "254.092,179.912|272.662,183.523|291.236,188.543|309.815,195.022|328.400,202.840|346.987,211.715|" & _
      "365.577,221.237|384.168,230.899|402.756,240.148|421.342,248.431|439.923,255.255|458.497,260.225|" & _
      "477.064,263.083|"
  s = s & "HL,OPEN,22|52.560,445.310|79.732,436.086|105.227,425.922|127.722,413.981|146.527,399.612|161.731,382.426|" & _
      "174.181,362.334|185.307,339.557|196.817,314.606|210.337,288.222|227.067,261.304|247.530,234.808|" & _
      "271.460,209.646|297.859,186.589|325.209,166.182|351.790,148.688|376.049,134.053|396.920,121.919|" & _
      "414.058,111.657|427.904,102.435|439.597,93.308|450.729,83.322|"
  s = s & "JMD,CLOSE,8|274.139,122.464|365.237,122.122|365.322,146.892|355.200,146.930|355.336,186.562|" & _
      "314.848,186.714|314.916,206.530|274.428,206.682|"
  s = s & "SHT,CLOSE,12|192.848,325.886|187.607,339.777|173.192,349.986|153.467,353.776|133.717,350.134|" & _
      "119.233,340.034|113.896,326.182|119.137,312.291|133.552,302.082|153.277,298.292|173.027,301.934|" & _
      "187.511,312.034|"
  s = s & "DGX1,OPEN,18|62.538,403.172|85.762,404.069|108.972,400.718|132.171,394.240|155.366,386.548|" & _
      "178.564,379.865|201.773,376.158|224.996,376.636|248.234,381.445|271.483,389.629|294.738,399.373|" & _
      "317.991,408.465|341.234,414.861|364.463,417.201|387.678,415.156|410.880,409.513|434.075,401.975|" & _
      "457.272,394.725|"
  s = s & "DGX2,OPEN,16|62.011,249.704|88.286,237.288|114.569,227.303|140.876,224.143|167.209,228.607|" & _
      "193.557,237.476|219.901,245.211|246.224,246.869|272.520,240.710|298.798,229.113|325.075,217.322|" & _
      "351.370,210.684|377.691,211.829|404.035,219.288|430.383,228.265|456.717,233.162"
  SampleFeatures = s
End Function
