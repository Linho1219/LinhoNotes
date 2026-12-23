Option Explicit

' 每组首行是高程和点数，随后每行是一对平面坐标
Public Sub ImportContours()
  Dim fileName As String, f As Integer, z As Double, count As Double
  Dim x() As Double, y() As Double, i As Long, n As Long, group As Long
  fileName = Replace(Trim$(InputBox("等高线文本文件的完整路径")), """", "")
  If Len(fileName) = 0 Then Exit Sub
  On Error GoTo Failed
  f = FreeFile
  Open fileName For Input As #f
  Do While ReadPair(f, z, count)
    group = group + 1
    If count < 2 Or count <> Fix(count) Then Err.Raise 5, , "节点数应为不小于 2 的整数"
    n = CLng(count)
    ReDim x(0 To n - 1): ReDim y(0 To n - 1)
    For i = 0 To n - 1
      If Not ReadPair(f, x(i), y(i)) Then Err.Raise 5, , "坐标行不足"
    Next i
    DrawContour x, y, n, z, False, True, True
  Loop
  Close #f
  ThisDrawing.Application.ZoomExtents
  ThisDrawing.Utility.Prompt vbCrLf & "已处理 " & group & " 组等高线。"
  Exit Sub
Failed:
  MsgBox "已读到第 " & group & " 组。" & Err.Description, vbExclamation
  On Error Resume Next
  Close #f
End Sub

Private Function ReadPair(ByVal f As Integer, a As Double, b As Double) As Boolean
  Dim row As String, fields() As String
  Do Until EOF(f)
    Line Input #f, row
    row = Trim$(Replace(Replace(row, vbTab, " "), ",", " "))
    If Len(row) > 0 Then
      Do While InStr(row, "  ") > 0
        row = Replace(row, "  ", " ")
      Loop
      fields = Split(row, " ")
      If UBound(fields) <> 1 Then Err.Raise 5, , "每行应有两个数: " & row
      a = CDbl(fields(0)): b = CDbl(fields(1))
      ReadPair = True
      Exit Function
    End If
  Loop
End Function
