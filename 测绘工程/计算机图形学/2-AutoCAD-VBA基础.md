# 2 AutoCAD VBA 基础

## Hello World

在 AutoCAD 中执行 `VBAIDE` 命令，即可唤出 VBA 开发环境。如果报错，需要按提示下载 AutoCAD VBA 环境。

![](./images/vbaide.png)

双击左侧的 `ThisDrawing`，激活右侧的代码编辑区。填入：

```vb
Sub HelloWorld()
  Debug.Print "Hello world!"
End Sub
```

点击工具栏中的 $\boxed{\blacktriangleright}$ 按钮，或按键盘上的 <kbd>F5</kbd>，即可看到下方的「立即窗口」中显示 `Hello world!`。如果下方没有「立即窗口」，可以点击菜单栏的 视图 → 立即窗口，或按 <kbd>Ctrl</kbd> <kbd>G</kbd> 唤出。

恭喜你成功运行了一个 AutoCAD VBA 程序！

这里的 `Sub` 是过程（subroutine）的意思，可以理解为一个不返回值的函数。我们稍后详细介绍。类似于 C++，VB 中的逻辑代码应该放在过程 `Sub` 和后续会提到的函数 `Function` 中，顶层的全局部分放置变量与类型定义。后续的示例代码会省略 `Sub` 的定义，运行时需要在外层加上。

VB 中，**关键字和变量名均不区分大小写**，例如不能用 `x` 和 `X` 分别表示变换前后的横坐标。整体上，VBA 是 Pascal 风格，即词首字母大写、其他小写，例如 `MsgBox`。不过为了方便，大部分代码中声明变量时还是使用驼峰或下划线命名。

通常，格式化工具会将可识别的关键字和命令修改为 Pascal 风格，例如 AutoCAD 的 VBA 编辑环境就会在换行时自动修改大小写。

正常情况下，每行一个语句，结尾不加分号。

- 若要将一个语句拆分至多行，需要在行尾添加续行符 `_`
- 若要将多个语句写在同一行中（压行），使用 `:` 分隔

使用 `'` 表示单行注释。VB 没有多行注释。

```vb
' 这是注释
```

## 变量与数据类型

### 变量

模块顶部应始终添加 `Option Explicit`，表示在使用变量前必须声明。地位类似于 JS 的 `'use strict'`。

声明变量和常量的语法：

```vb
' 声明一个变量：
Dim 变量名 As 类型名

' 同时声明多个变量：
Dim 变量名1 As 类型名1, 变量名2 As 类型名2
```

**变量声明时不能按值初始化**，变量初始值为对应类型的初始值。

### 数据类型

基本类型：

- `Integer`：16 位整数（历史原因），少用；默认值为零
- `Long`：32 位整数，通常整数用这个；默认值为零
- `Single`：单精度浮点数；默认值为零
- `Double`：双精度浮点数；默认值为零
- `String`：字符串，长度任意；默认值为空字符串
- `Boolean`：布尔值，占 2 字节；默认值为假
- `Date`：时间戳
- `Variant`：可变类型，类似 C++ 的 `std::any`，性能较差

未显式指定类型的变量默认为 `Variant` 类型。

普通变量使用 `=` 赋值。

例如：

```vb
Option Explicit

Dim x As Double, y As Double, z As Double
x = 453210.5
y = 3876540.8
z = 125.3

Dim rotationAngle As Double
rotationAngle = 45.5

Dim pointColor As Long
pointColor = 1

Dim layerName As String
layerName = "地形-等高线"

Dim isVisible As Boolean
isVisible = True
```

- 数字字面量直接写出，会按需发生自动转换，也可以手动在数字结尾添加符号来指定类型，例如 `20#`、`15.5!` 等。有四种后缀：

  | 后缀 | 类型      |
  | ---- | --------- |
  | `%`  | `Integer` |
  | `&`  | `Long`    |
  | `!`  | `Single`  |
  | `#`  | `Double`  |

  因此 `1.0` 等效于 `1#`。

- 字符串字面量使用双引号 `"` 括起

- 布尔型字面量为 `True` 和 `False`

### 类型转换

VBA 中常用的类型转换函数有：

- `CInt`：转换为整型 `Integer`，四舍五入
- `CLng`：转换为长整型 `Long`，四舍五入
- `CDbl`：转换为双精度浮点 `Double`
- `CSng`：转换为单精度浮点 `Single`
- `CStr`：转换为字符串 `String`
- `CVar`：转换为 `Variant` 类型

### 结构体

结构体必须定义在模块顶部。

```vb
Type EdgeInfo
  yMin As Long
  yMax As Long
  x As Double
End Type
```

然后使用 `.` 访问成员：

```vb
Dim edge As EdgeInfo;

edge.yMin = 1
edge.yMax = 5
edge.x = 2
```

### 常量

常量必须提供初始值。常量声明语法：

```vb
Const 常量名 As 类型名 = 值
```

例如：

```vb
Const PI As Double = 3.141592653589793
Const DEG_TO_RAD As Double = PI / 180
Const RAD_TO_DEG As Double = 180 / PI

Const COLOR_RED As Long = 1
Const COLOR_BLUE As Long = 5
Const COLOR_GREEN As Long = 3

Const MAP_SCALE As Long = 1000

Const X_MIN As Double = 450000
Const X_MAX As Double = 460000
```

> [!tip]
>
> VB 的 `Const` 常量类似于 C++ 的编译期常量 `constexpr`，不能由运行时决定。
>
> ```vb
> Const PI As Double = 4 * Atn(1) ' [!code error] 编译错误: 要求常数表达式
> ```
>
> VB 没有内建的圆周率 $\pi$ 常量。所以最佳实践就是朴素地硬编码：
>
> ```vb
> Const PI As Double = 3.141592653589793
> ```

### 数组

提供定长数组、定长多维数组和变长数组。可以使用 `LBound(数组[, 维度])` 和 `UBound(数组[, 维度])` 查询数组指定维度的最小和最大值，**注意维数从 `1` 开始**。

```vb
' 定长数组
Dim fixedArr(0 To 9) As Double
Debug.Print LBound(fixedArr) ' 0
Debug.Print UBound(fixedArr) ' 9

' 定长多维数组
Dim matrix(0 To 19, 0 To 29) As Double
Debug.Print UBound(matrix) ' 19
Debug.Print UBound(matrix, 1) ' 19
Debug.Print UBound(matrix, 2) ' 29

' 变长数组
Dim dynamicArr() As Double, n As Integer
n = 39
' 重新分配空间，不复制数据
ReDim dynamicArr(0 To n)
' 重新分配空间，复制数据
ReDim Preserve dynamicArr(0 To 2 * n)
```

使用 `ReDim` 对变长数组重新分配空间后，会开辟新的连续内存空间，默认不会把原有的数据复制到新位置。使用 `ReDim Preserve` 时，原有数据将复制到新位置。

数组使用圆括号 `()` 访问元素。

例如：

```vb
Dim elevations(0 To 99) As Double
elevations(0) = 125.3
elevations(1) = 126.7

Dim matrix(0 To 9, 0 To 9) As Double
matrix(0, 0) = 1

Dim coords() As Double
Dim nPts As Long
nPts = 500
ReDim coords(0 To nPts)
coords(0) = 1

ReDim coords(0 To nPts + 1) ' 重分配，不复制数据
Debug.Print coords(0) ' 0
coords(0) = 2

ReDim Preserve coords(0 To nPts + 2) ' 重分配，复制数据
Debug.Print coords(0) ' 2
```

> [!tip]
>
> 变长数组第一次 `ReDim` 之前不能操作。
>
> ```vb
> Dim dynamicArr() As Double
> Debug.Print LBound(dynamicArr) ' [!code error] 运行时错误 '9': 下标越界
> ```

除了这两种数组之外，还有一个 `Array` 函数可以构造 `Variant` 型数组：

```vb
Dim arr As Variant
arr = Array(10, 20, 30, 40, 50)

Dim names As Variant
names = Array("Alice", "Bob", "Castorice")
```

`Array` 函数会自动创建一个以 `0` 为下界的数组，并将各参数依次存入数组元素中。在一般操作中其与正常数组的行为一致。

## 运算符

整体优先级为 算术运算符 > 比较运算符 > 逻辑运算符，和常见语言是一致的。

### 算术运算符

| 算符  | 含义       | 示例                 |
| ----- | ---------- | -------------------- |
| `+`   | 加         | `2 + 1` → 3          |
| `-`   | 减         | `3 - 1` → 2          |
| `*`   | 乘         | `2 * 2` → 4          |
| `/`   | 浮点除     | `9 / 4` → 2.25       |
| `\`   | 整数除     | `9 \ 4` → 2          |
| `Mod` | 整数模     | `9 Mod 4` → 1        |
| `^`   | 幂         | `2 ^ 3` → 8          |
| `&`   | 字符串连接 | `"a" & "b"` → `"ab"` |

注意：`/`、`\`、`Mod` 三种除法在除数为零时均会报错。

```vb
MsgBox 1 / 0 ' [!code error] 运行时错误 '11': 除数为零
```

此外还有一些常用数学函数：

- `Abs` 绝对值
- `Sgn` 取符号（正数返回 `1`，零返回 `0`，负数返回 `-1`）
- `Sin` 正弦（参数为弧度，下同）
- `Cos` 余弦
- `Tan` 正切
- `Atn` 反正切
- `Int` 向下取整
- `Fix` 向零取整
- `Round` 四舍五入取整（向偶数）

向上取整可使用 `-Int(-x)`。

### 比较运算符

- `=` 等于
- `<>` 不等于
- `>` 大于
- `<` 小于
- `>=` 大于等于
- `<=` 小于等于

数值比较大小，字符串比较字典序。

### 逻辑运算符

- `Not` 逻辑非
- `And` 逻辑与
- `Or` 逻辑或
- `Xor` 逻辑异或

优先级为 `Not` > `And` > `Or` > `Xor`。

### 判断表达式

类似其他语言中的三元运算符 `c ? v1 : v2`，VBA 提供了 `IIf` 函数，第一个参数为条件表达式，其为真时返回第二个参数，为假时返回第三个参数。

```vb
Dim num as Long

num = 120
Debug.Print IIf(num > 100, "Large", "Small") ' Large

num = 80
Debug.Print IIf(num > 100, "Large", "Small") ' Small
```

## 流程控制

### 判断语句

`If-Then-Else` 语句（注意 `ElseIf` 中间连在一起，没有空格）：

```vb
' 单行
If elevation > 500 Then pointColor = 1

' 多行，结尾需要添加 End If
If elevation > 300 Then
  pointColor = 2
End If

If elevation > 200 Then
  pointColor = 3
ElseIf elevation > 100 Then
  pointColor = 4
Else
  pointColor = 5
End If
```

`Select-Case` 语句（类似 switch-case 但不会 fall-through；默认分支使用 `Case Else`）：

```vb
Select Case name
  Case "IAcadLine": nLines = nLines + 1
  Case "IAcadCircle": nCircles = nCircles + 1
  Case "IAcadLWPolyline": nPolylines = nPolylines + 1
  Case "IAcadPoint": nPoints = nPoints + 1
  Case Else: nOthers = nOthers + 1
End Select
```

### 循环语句

`For-Next`：已知循环次数（范围）

```vb
Dim i As Integer, j As Integer
For i = 0 To 2
  For j = 0 To 2
    Debug.Print i & "," & j
  Next j
Next i
```

`Do While-Loop`：根据条件终止循环

```vb
Dim k As Integer
Do While k < 5
  k = k + 1
  Debug.Print k
Loop
```

`For Each-Next`：遍历集合对象（注意 `For` 和 `Each` 之间有空格）

```vb
Dim ent As AcadEntity
For Each ent In ThisDrawing.ModelSpace
  Debug.Print ent.Layer
Next ent
```

## 过程与函数

### 基本语法

可以将过程 `Sub` 理解为无返回值的函数，函数 `Function` 理解为有返回值的函数。可以通过加 `Public` 或 `Private` 控制其是否在模块外也可使用。

```vb
' 过程定义
[Public/Private] Sub 过程名(参数列表)
  ' 语句
End Sub

' 过程调用（两种语法等效）
过程名 参数列表
Call 过程名(参数列表)

' 函数定义
[Public/Private] Function 函数名(参数列表) As 返回值类型
  ' 语句
  函数名 = 返回值
End Function

' 函数调用
函数名(参数列表)
```

例如：

```vb
' 过程：根据输入坐标绘制测量控制点（无返回值）
Public Sub DrawControlPoint(X As Double, Y As Double, Pname As String)
  Dim Center(0 To 2) As Double
  Center(0) = X
  Center(1) = Y
  Center(2) = 0
  ' 绘制控制点圆圈
  ThisDrawing.ModelSpace.AddCircle Center, 0.5
  ' 绘制点名字注记
  ThisDrawing.ModelSpace.AddText Pname, Center, 1.2
End Sub

' 调用过程
DrawControlPoint 100, 200, "A"
Call DrawControlPoint (100, 200, "A")

' 函数：计算平面两点间距离
Public Function Distance(X1 As Double, Y1 As Double, _
    X2 As Double, Y2 As Double) As Double
  Distance = Sqr((X2 - X1) ^ 2 + (Y2 - Y1) ^ 2)
End Function

' 调用函数
Dim d As Double
d = Distance(100, 200, 300, 400)
```

使用 `Exit Sub`（`Exit Function`）提前跳出过程（函数）。

```vb
Function foo(num As Long) As Boolean
  If num = 42 Then
    foo = True
    Exit Function
  End If
  foo = False
End Function

Sub test()
  Debug.Print foo(10) ' False
  Debug.Print foo(42) ' True
End Sub
```

### 参数传递

参数传递有传址 `ByRef` 和传值 `ByVal` 两种，**默认为传址**。

```vb
Sub addByVal(ByVal x As Long)
  x = x + 1
End Sub

Sub addByRef(x As Long) ' 也可写作 ByRef x As Long
  x = x + 1
End Sub

Sub test()
  Dim foo As Long
  Debug.Print foo ' 0
  addByVal foo
  Debug.Print foo ' 0
  addByRef foo
  Debug.Print foo ' 1
End Sub
```

参数表结尾可以定义可选参数：

```vb
Sub DrawText(X As Double, Y As Double, Optional TextHeight As Double = 2.5)
  ' ...
End Sub
```

数组作为参数时，不指定数组容量。

```vb
Sub DrawPoints(Pts() As Double, Count As Integer)
  Dim i As Integer
  For i = 1 To Count
    Dim C(0 To 2) As Double
    C(0) = Pts(i, 1)
    C(1) = Pts(i, 2)
    ThisDrawing.ModelSpace.AddCircle C, 0.4
  Next i
End Sub
```

### 宏与过程

`Public` 的过程成为 AutoCAD 宏。

执行命令 `VBARUN`，将显示宏弹窗，使用鼠标选择宏并点击运行。命令 `-VBARUN` 不显示弹窗，后加宏名即可直接运行。

例如有过程：

```vb
Public Sub test()
  MsgBox "Hello world!"
End Sub
```

则可在 AutoCAD 中使用 `-VBARUN test` 命令执行。

## 错误处理

VBA 中使用 `On Error` 语句规定错误处理方式，其生效范围是从该语句开始，直到下一个 `On Error` 语句修改它的行为，或是直到过程（或函数）结束。

有三种选项：

- `On Error Resume Next`：忽略错误，继续执行
- `On Error GoTo 标签`：发生错误后，跳转到指定标签
- `On Error GoTo 0`：关闭当前过程的错误处理，恢复默认错误行为

例如：

```vb
Sub test1()
  On Error Resume Next
  Dim a As Double, b As Double
  a = 1 / 0 ' 错误忽略，继续执行

  On Error GoTo 0
  b = 1 / 0 ' [!code error] 运行时错误 '11': 除数为零
End Sub

Sub test2()
  On Error GoTo ErrorHandler
  Dim a As Double
  a = 1 / 0 ' 跳转到 ErrorHandler
  Exit Sub

ErrorHandler:
  Debug.Print "发生错误：" & Err.Description
  ' 打印 发生错误：除数为零
End Sub
```

注意若使用 `On Error GoTo 标签`，则错误处理代码前需要添加 `Exit Sub`，

## AutoCAD 集成

AutoCAD 通过对象模型操作图形。对象有**属性**（如颜色）、**方法**（如创建、删除）和事件。AutoCAD 中使用 `ThisDrawing` 代表当前图形文档，其常用属性有：

- `ThisDrawing.ModelSpace`：模型空间，包含全部图形实体
- `ThisDrawing.Layers`：图层集合
- `ThisDrawing.SelectionSets`：选择集集合
- `ThisDrawing.Utility`：用户交互与单位转换工具

AutoCAD 中图形实体的通用类型为 `AcadEntity`，也有更具体的类型例如 `AcadPoint`、`AcadLine`。对于不熟悉的类型，可以在编辑器中右键点击属性或对象，选择「快速信息」，即可看到对应的类型。

使用 `TypeOf...Is` 在代码中判断对象类型：

```vb
Dim ent As AcadEntity
Dim count As Long
For Each ent In ThisDrawing.ModelSpace
  If TypeOf ent Is AcadLine Then
    count = count + 1
  End If
Next ent
MsgBox "共有 " & count & "个 AcadLine"
```

### 对象引用

**特别地，对于非基本数据类型（对象），不能直接赋值，需要使用 `Set` 关键字建立引用**：

```vb
Dim ms As AcadModelSpace

' 正确：使用 Set
Set ms = ThisDrawing.ModelSpace

' 错误：直接赋值
ms = ThisDrawing.ModelSpace ' [!code error] 编译错误: 参数不可选
```

建立引用后 `ms` 只是指向 `ThisDrawing.ModelSpace`，没有发生拷贝。要释放引用，使用 `Nothing`：

```vb
Set ms = Nothing
```

使用 `Type` 定义的结构体仍然是基本数据类型，不使用 `Set`。若对基本数据类型使用 `Set`，将报错。

```vb
Private Type TestType
  Foo As Long
End Type

Sub TestSub()
  Dim var1 As TestType, var2 As TestType
  var1.Foo = 514
  var2 = var1
  var1.Foo = 114
  Debug.Print var1.Foo & ", " & var2.Foo ' 114, 514
End Sub

Sub WrongSub()
  Dim var1 As TestType, var2 As TestType
  Set var2 = var1 ' [!code error] 编译错误: 要求对象
End Sub
```

### 创建图形

坐标使用含三个 `Double` 元素的数组表示 $(X,Y,Z)$，点坐标使用世界坐标系 WCS。角度参数使用弧度，距离使用图形单位。

- 创建点：`ModelSpace.AddPoint(点)`
- 创建直线：`ModelSpace.AddLine(起点, 终点)`
- 创建圆：`ModelSpace.AddCircle(圆心, 半径)`
- 创建圆弧：`ModelSpace.AddArc(圆心, 半径, 起始角, 终止角)`

例如：

```vb
Dim p1(0 To 2) As Double, p2(0 To 2) As Double
p2(0) = 300: p2(1) = 200

Dim line As AcadLine
Set line = ThisDrawing.ModelSpace.AddLine(p1, p2)

line.Color = acBlue
line.Lineweight = acLnWt050 ' 0.50 mm
line.Layer = "辅助线" ' 图层须已存在
line.Update ' 更新对象显示
ThisDrawing.Regen acActiveViewport ' 重生成当前视口
```

常用属性和方法：

- 颜色 `.Color`，可以使用如 `acRed`、`acGreen`、`acBlue` 等颜色常量
- 图层 `.Layer`
- 删除 `.Delete()`

### 拾取与选择集

`ThisDrawing.Utility.GetEntity` 用于交互拾取一个实体，返回对象和拾取点。

```vb
Dim ent As AcadEntity, pickPt As Variant
ThisDrawing.Utility.GetEntity ent, pickPt, "请选择直线: "
If TypeOf ent Is AcadLine Then
  ent.Color = acGreen
  ent.Update
End If
```

在需要同时对多个图形对象进行批量操作时，逐个拾取的 `GetEntity` 方法效率较低。AutoCAD **选择集**对象用于批量选择、过滤和处理实体，既支持用户在屏幕上框选，也支持程序按几何条件或属性条件自动筛选。

使用 `ThisDrawing.SelectionSets.Add` 方法创建选择集。选择集将保存在图形数据库中，名称必须唯一。使用后，调用 `Delete` 方法删除选择集本身，**删除选择集不会删除其中的图形**。

```vb
Dim ss As AcadSelectionSet, ent As AcadEntity
Dim filterType(0 To 1) As Integer, filterData(0 To 1) As Variant

' 如已有名为 SS1 的选择集，将其删除
On Error Resume Next
ThisDrawing.SelectionSets.Item("SS1").Delete
On Error GoTo 0

Set ss = ThisDrawing.SelectionSets.Add("SS1")
filterType(0) = 0: filterData(0) = "LINE"
filterType(1) = 8: filterData(1) = "辅助线"
ss.SelectOnScreen filterType, filterData
For Each ent In ss
  ent.Color = acRed
  ent.Update
Next ent
ss.Delete
```

选择集对象提供了多种方法，适用于不同的选择场景：

- `Select(acSelectionSetAll)`：选中模型空间中的所有对象
- `SelectAtPoint(Point, filterType, filterData)`：选中经过指定坐标点的所有对象
- `SelectByPolygon(Mode, PointsArray, filterType, filterData)`：按交叉窗口或多边形区域选择对象
- `SelectOnScreen(filterType, filterData)`：暂停程序，由用户在屏幕上通过框选或点选方式选择对象

其中的 `filterType` 和 `filterData` 为选择过滤器，是两个长度一致的数组，同索引的键与值一一对应，基于 AutoCAD DXF 组码筛选，常用组码有：

- 组码 `0`：实体类型，如 `"LINE"`（直线）、`"CIRCLE"`（圆）、`"LWPOLYLINE"`（轻型多义线）
- 组码 `8`：图层名称
- 组码 `62`：对象颜色，如 `1`（红色）、`3`（绿色）
- 组码 `6`：线型名称，如 `"DASHED"`

### 图层

```vb
Dim lyr As AcadLayer
Set lyr = ThisDrawing.Layers.Add("等高线")
lyr.Color = acGreen
Set ThisDrawing.ActiveLayer = lyr
lyr.Lock = True
' 遍历：For Each lyr In ThisDrawing.Layers ... Next lyr
```

`ThisDrawing.Layers` 的属性与方法：

- `.Count` 图层数
- `.Item(名称或索引)` 获取图层
- `.Add(名称)` 添加图层

图层的属性与方法：

- `.LayerOn` 开关
- `.Freeze` 冻结
- `.Lock` 锁定
- `.Delete` 删除

### 系统变量与命令

AutoCAD 提供了 `ThisDrawing.GetVariable(名称)` 方法用于读取系统变量，`SetVariable 名称, 值` 用于设置变量。常用变量有：

- `CLAYER` 当前图层
- `OSMODE` 对象捕捉
- `GRIDMODE` 栅格
- `ORTHOMODE` 正交绘图
- `AUNITS` / `AUPREC` 角度格式与精度
- `LUNITS` / `LUPREC` 长度格式与精度

`OSMODE` 为位掩码：`1` 端点、`2` 中点、`4` 圆心，可相加组合。临时修改时先保存原值，结束后恢复。

```vb
Dim oldMode As Variant
oldMode = ThisDrawing.GetVariable("OSMODE")
ThisDrawing.SetVariable "OSMODE", 0
' 执行操作
ThisDrawing.SetVariable "OSMODE", oldMode
```

使用 `ThisDrawing.SendCommand` 方法发送 AutoCAD 命令，例如：

```vb
ThisDrawing.SendCommand "_CIRCLE 100,100 50 " & vbCr
```

空格和 `vbCr` 可作为命令输入的确认。

## 调试

AutoCAD VBA 开发环境中提供了一些调试功能。

点击语句左侧的灰色部分或按键盘上的 <kbd>F9</kbd> 即可添加断点，断点显示为深红色。程序运行到断点处会暂停，当前位置以黄色高亮显示。

此时可以在后续位置右键选择「执行到此位置」，点击工具栏中的 $\boxed{\blacktriangleright}$ 按钮或按键盘上的 <kbd>F5</kbd> 可继续向下执行直到下一个断点，点击工具栏中的 $\boxed{\blacksquare}$ 即可中断并结束程序。

在表达式上右键选择「添加监视」，在弹出窗口配置后即可在「监视窗口」中看到所监视表达式的实时值。如果未显示监视窗口，可以从菜单栏的 视图 → 监视窗口 调出。
