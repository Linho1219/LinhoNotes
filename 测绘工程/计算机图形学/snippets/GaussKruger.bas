Option Explicit

Private Const PI As Double = 3.14159265358979
Private Const CSV_PATH As String = ""

Private Function DMS(ByVal deg As Long, ByVal minutes As Long, ByVal seconds As Double) As Double
  DMS = deg + minutes / 60 + seconds / 3600
End Function

' 输入为十进制度，输出为北坐标、东坐标（米，不冠带号）
Private Sub ProjectGK(ByVal lat As Double, ByVal lon As Double, ByVal lon0 As Double, _
    ByRef north As Double, ByRef east As Double)
  Const a As Double = 6378137#
  Const f As Double = 1# / 298.257223563
  Dim e2 As Double, ep2 As Double, phi As Double, u As Double
  Dim n As Double, t As Double, c As Double, meridian As Double

  e2 = 2 * f - f * f
  ep2 = e2 / (1 - e2)
  phi = lat * PI / 180
  u = (lon - lon0) * PI / 180 * Cos(phi)
  n = a / Sqr(1 - e2 * Sin(phi) ^ 2)
  t = Tan(phi) ^ 2
  c = ep2 * Cos(phi) ^ 2

  meridian = a * ((1 - e2 / 4 - 3 * e2 ^ 2 / 64 - 5 * e2 ^ 3 / 256) * phi _
      - (3 * e2 / 8 + 3 * e2 ^ 2 / 32 + 45 * e2 ^ 3 / 1024) * Sin(2 * phi) _
      + (15 * e2 ^ 2 / 256 + 45 * e2 ^ 3 / 1024) * Sin(4 * phi) _
      - 35 * e2 ^ 3 / 3072 * Sin(6 * phi))
  north = meridian + n * Tan(phi) * (u ^ 2 / 2 _
      + (5 - t + 9 * c + 4 * c ^ 2) * u ^ 4 / 24 _
      + (61 - 58 * t + t ^ 2 + 600 * c - 330 * ep2) * u ^ 6 / 720)
  east = 500000# + n * (u + (1 - t + c) * u ^ 3 / 6 _
      + (5 - 18 * t + t ^ 2 + 72 * c - 58 * ep2) * u ^ 5 / 120)
End Sub

Public Sub BatchGaussKruger()
  Dim data As Variant, pt As Variant, zone As Long
  Dim x As Double, y As Double, rowText As String, outputFile As Object
  data = Array(Array("Beijing", DMS(39, 54, 26.54), DMS(116, 23, 29.63)), _
      Array("Shanghai", 31.23, 121.47), Array("Guangzhou", 23.13, 113.26))

  If Len(CSV_PATH) > 0 Then
    Set outputFile = CreateObject("Scripting.FileSystemObject").CreateTextFile(CSV_PATH, False)
  End If
  rowText = "City,Zone,X(m),Y(m)"
  Debug.Print rowText
  If Not outputFile Is Nothing Then outputFile.WriteLine rowText
  For Each pt In data
    zone = -Int(-pt(2) / 6)
    ProjectGK pt(1), pt(2), 6 * zone - 3, x, y
    rowText = pt(0) & "," & zone & "," & Format$(x, "0.00") & "," & Format$(y, "0.00")
    Debug.Print rowText
    If Not outputFile Is Nothing Then outputFile.WriteLine rowText
  Next pt
  If Not outputFile Is Nothing Then outputFile.Close
End Sub
