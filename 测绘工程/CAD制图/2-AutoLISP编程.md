# 2 AutoLISP 编程

> [!caution]
> 
> 整理中，本页含未经人类审编的 LLM 生成初稿。

## AutoLISP 介绍与 Visual LISP 开发环境

在 AutoCAD 中执行命令 `VLIDE`，即可启动 AutoCAD 内置的 Visual LISP 开发环境。点击左上角新建文件（<kbd>Ctrl</kbd> <kbd>N</kbd>），即可打开编辑窗口。

![](./images/vlide.png)

在编辑区输入以下内容：

```lisp
(defun c:test()
  (princ "Hello world!")
  (princ)
)
```

然后点击工具栏中的「加载活动编辑窗口」按钮 $\boxed{\color{cyan}{^\square}\color{red}{\downarrow}}$，回到 AutoCAD 主窗口中执行命令 `TEST`，即可看到输出 `Hello world!`：

```
命令: TEST
Hello world!
```

这就运行了第一个 AutoLISP 程序。

> Lisp（过去拼写为 LISP）是具有悠久历史的计算机编程语言家族，有独特的**完全用圆括号的前缀符号表示法**。它起源于 1958 年，是现今第二悠久而仍广泛使用的高级编程语言（只有 FORTRAN 编程语言比它更早一年）。AutoLISP 是由 LISP 衍生出的编程语言，于 1986 年问世，用于 AutoCAD 及其相关的各种产品。
>
> *——摘自 Wikipedia，有修改*

## 表达式

**在 AutoCAD 主窗口的命令框中**，以左括号开头时，AutoCAD 会把输入看作 AutoLISP 表达式。可以用此方法便捷地测试 AutoLISP 表达式，在命令框中输入表达式后按 <kbd>Enter</kbd> 即可得到值。

也可以在 Visual LISP 环境中测试。写好表达式之后选定，点击工具栏中的「加载选定代码」按钮 $\boxed{\color{cyan}{^{()}}\color{red}{\downarrow}}$ 可以只加载选定的部分，求值结果会显示在 Visual LISP 控制台中。如果没有显示控制台，可以按 <kbd>F6</kbd> 或从点击菜单中点击 视图 → LISP 控制台。

Lisp 中一切操作皆为函数调用，一切函数调用均为 `(函数名 操作数1 操作数2 ...)` 的前缀格式，变量定义、算术运算也不例外。

### 变量定义

使用 `setq` 定义或赋值变量。这个逻辑和 Python 类似，无需提前声明。

```lisp
(setq k 1)     ; 声明 k=1
(setq x 3 y 4) ; 声明 x=3, y=4
```

其中的 `;` 表示单行注释。

这样定义的变量，**作用域是全局的**。

### 数值表达式

`+`、`-`、`*`、`/` 也以函数形式呈现。其他常用函数还有：

- 取模 `rem`
- 平方根 `sqrt`
- 乘方 `expt`
- 绝对值 `abs`
- 向零取整 `fix`，舍去小数部分
- 最小值 `min`、最大值 `max`

```lisp
(+ 2 3 4)   ; 2+3+4=9
(- 10 2 3)  ; 10-2-3=5
(* 5 6)     ; 5*6=30
(/ 5 2)     ; 5/2=2，整数除法舍去小数部分
(/ 5.0 2)   ; 5.0/2=2.5
(/ (+ 2 3) 2.0) ; (2+3)/2.0=2.5

(rem 10 3)  ; 10%3=1
(sqrt 25)   ; sqrt(25)=5.0
(expt 2 3)  ; 2^3=8
(abs -5)    ; 5
(fix 3.25)  ; 3
(fix -3.25) ; -3
(min 1 2 3) ; 1
(max 1 2 3) ; 3
```

AutoLISP 只提供三个三角函数：正弦 `sin`、余弦 `cos` 和反正切 `atan`（注意不要和 AutoCAD VBA 中的反正切 `Atn` 混淆），此外还提供了圆周率的内建常量 `pi` 可以直接使用。

```lisp
(sin (/ pi 6)) ; sin(pi/6)=0.5
(cos (/ pi 3)) ; cos(pi/3)=0.5
(* (atan 1) 4) ; atan(1)*4=3.14159
```

AutoLISP 中的浮点数称为 `real`，是双精度浮点数，自然也逃脱不了 $0.1+0.2\ne0.3$ 的命运。`equal` 函数可以设置一个可选容差，用于判断模糊相等。

```lisp
(= (+ 0.1 0.2) 0.3)          ; nil
(equal (+ 0.1 0.2) 0.3)      ; nil
(equal (+ 0.1 0.2) 0.3 1e-8) ; T
```

### 逻辑表达式

比较运算符有 `=`、`/=`、`>`、`<`、`>=`、`<=`，注意不等于是 `/=`（斜杠 `/` + 等号 `=`，不是 `!=`）。逻辑运算符有 `and`、`or`、`not`。

布尔量使用 `T` 和 `nil`。其中 `nil` 表示假或空表，**其他值均视为真，包括 `0` 和空字符串**。`T` 表示真，习惯上使用大写，但是小写也是支持的，因此不要用 `t` 作临时变量。

```lisp
(= 1 1.0)   ; T
(/= 2 3)    ; T
(> 5 3)     ; T
(<= 6 2)    ; nil
(and T nil) ; nil
(or T nil)  ; T
(not nil)   ; T
(not 0)     ; nil，因为 0 为真值
```

### 字符串表达式

字符串使用双引号 `"` 引起。这里介绍三个常用函数：

- `strcat` 合并多个字符串
- `substr` 接收字符串、**起始下标（从 1 开始）和子串长度**，返回子串
- `strcase` 更改大小写，第二个参数为假转大写，为真转小写

```lisp
(strcat "Hello" " " "world!") ; "Hello world!"

(substr "qwerty" 2 3) ; "wer"
       ; 123456

(strcase "Case")     ; "CASE"
(strcase "Case" nil) ; "CASE"
(strcase "Case" T)   ; "case"
```

## 流程控制

### 函数与命令的定义

我们刚才在 hello world 环节已经定义过一个函数。函数定义的语法为：

```lisp
(defun 函数名 (参数列表 / 局部变量列表)
  函数体
)
```

前面提到，`setq` 定义的变量是全局的。而函数头部这里定义的参数与局部变量仅在函数内生效，之后再 `setq` 赋值时不会泄露。

将下面的代码保存为纯文本文件 `test.lsp`。在 AutoCAD 中用 `APPLOAD` 加载自己编写的文件。修改文件后要重新加载。后文以 `defun` 开头的函数定义可以依次追加到同一个文件中。其余试算语句在命令行单独执行，以免每次加载都要求选点、选对象。

```lisp
(defun hyp (x y / s)
  (setq s (+ (* x x) (* y y)))
  (sqrt s)
)

(defun c:mydist (/ dx dy)
  (setq dx (getreal "\n输入横坐标增量：")
        dy (getreal "\n输入纵坐标增量："))
  (princ (strcat "\n距离为 " (rtos (hyp dx dy) 2 3))))
  (princ)
)
```

- `defun` 后依次为函数名、参数及局部变量表、函数体。`(x y / s)` 中，`x`、`y` 是调用时传入的参数，斜线后的 `s` 是局部变量。**注意斜线两侧都要留空格，这是因为 AutoLISP 中斜杠 `/` 可以作为标识符的一部分**，如果写 `(defun foo (a/b) ...)` 那么函数将有一个名为 `a/b` 的参数。
- **函数以最后一个表达式的值为返回值**，所以直接在命令行输入 `(hyp 3 4)` 并按 <kbd>Enter</kbd>，返回 `5.0`。故可继续写 `(* 2 (hyp 3 4))`。
- **若函数名以 `c:` 开头，则成为一个可以在 AutoCAD 主窗口中执行的命令**。在主窗口中，无需括号，直接输入 `MYDIST` 并按 <kbd>Enter</kbd>，依次输入 3 和 4，即可得到输出 5。**命令函数不应有参数**，否则在主窗口中执行将报错：`; 错误: 参数太少`。
- **`princ` 是 AutoLISP 提供的输出内容函数**，`"\n"` 换行。
- 由于函数的最后一个表达式是返回值，而 AutoCAD 会在执行结束后将返回值也一并打印到命令行。`c:mydist` 倒数第二行的 `princ` 将会返回其输出的字符串，如果在这里结束函数，`princ` 输出字符串之后 AutoCAD 会再输出函数的返回值，导致输出两边。因此，在末尾添加一个单独的 `(princ)`，使之没有返回值，安静地结束。而 `hyp` 却是需要这个返回值，不能再添加 `(princ)`，否则外层调用就拿不到距离了。

::: example

编写一个函数 $f(x,y)=\sqrt{x^2+y^2}+x^2+3xy-x-2y$。

---

```lisp
(defun f4 (x y)
  (- (+ (sqrt (+ (* x x) (* y y))) (* x x) (* y x 3)) x (* y 2))
)
```

:::

### 条件判断

AutoLISP 中的 `if` 仍然是函数的形式，与 Excel 中的 `IF` 函数有些类似。第一个参数是条件，第二个参数是条件成立时执行的表达式，第三个参数不成立时执行的表达式。第三个参数也可以省略。

```lisp
(if 条件 成立表达式)
(if 条件 成立表达式 不成立表达式)

```

如果一个分支有不只一个语句（表达式），需要使用 `progn` 包起来。

```lisp
(if (/= b 0)
  (progn
    (setq q (/ (float a) b))
    (princ q)
  )
  (princ "\n缺少输入或除数为零。")
)
```

**再次强调这里 `(if (/= b 0) ...)` 不可以省略为 `(if b ...)`**！我们前面提到了除了 `nil` 外的一切值均是真值，因此零也是真值。

```lisp
(if 0 (princ "0 is T") (princ "0 is nil"))
; 0 is T
```

多种情况的判断可以使用 `cond`，它按顺序寻找**第一个**成立的分支并执行，有些像 Go 语言中不带值的 `switch`。每个分支外面还要有一对括号，一个分支内可直接写多个表达式，不需要再加 `progn`。

```lisp
(defun calc (x y op)
  (cond
    ((= op 1) (+ x y))
    ((= op 2) (- x y))
    ((= op 3) (* x y))
    ((and (= op 4) (/= y 0)) (/ (float x) y))
    (T nil)
  )
)
```

### 循环

AutoLISP 中有 `repeat`、`while`、`foreach` 三种循环。

`repeat` 是最简单的循环，第一个参数指定循环次数，后续的参数为循环执行的表达式。

```lisp
(repeat 次数 表达式1 表达式2 ...)

(repeat 3 (princ "1") (princ "2")) ; 121212
```

`while` 的第一个参数是条件，后续的参数为循环执行的表达式。只要条件为真，就会一直执行。

```lisp
(while 条件 表达式1 表达式2 ...)

(setq i 1)
(while (<= i 5)
  (princ i)
  (setq i (+ i 1))
)
; 12345
```



## 表

## 输入与数据转换

## 图形操作

## 选择集

## 文件操作







### 输入与类型转换

| 表达式 | 返回值 |
| --- | --- |
| `(getint "\n点号：")` | 整数 |
| `(getreal "\n高程：")` | 实数 |
| `(getstring T "\n说明：")` | 字符串，`T` 允许包含空格 |
| `(getpoint "\n起点：")` | 点坐标表 |
| `(getpoint p "\n终点：")` | 以 p 为基点显示橡皮筋线，返回新点 |
| `(getcorner p "\n对角点：")` | 拖出矩形框，返回另一角点 |
| `(getdist p "\n距离：")` | 键入的距离或从 p 量取的距离 |
| `(getangle "\n角度：")` | 以弧度表示的角 |

`getreal`、`getpoint` 等直接回车通常返回 `nil`，按 <kbd>Esc</kbd> 则中断程序。要强制下一次输入为正数，可先执行 `(initget 7)`，其中 $7=1+2+4$，依次禁止空输入、零、负数。

```lisp
(atoi "123")                ; 123
(atof "12.34")              ; 12.34
(itoa 12)                   ; "12"
(rtos 12.3456 2 2)          ; "12.35"，十进制，保留两位小数
(strcat "K" (itoa 12))      ; "K12"
(strlen "ABC")              ; 3
(substr "T12" 2)            ; "12"，从第 2 个字符直到末尾
(strcase "abc")             ; "ABC"
```

`strcat` 只能拼字符串。点号 `"003"` 若先转整数再转回字符串，就只剩 `"3"`。`rtos` 的末尾零是否显示还受 `DIMZIN` 影响。

## 条件判断



## 表与点坐标

`(3 4 0)` 作为表达式会尝试调用名为 3 的函数。要表示数据，在左括号前加单引号，禁止求值。要用变量的**值**构造表，用 `list`。

```lisp
(setq x 3 y 4)
'(x y 0)                    ; (X Y 0)
(setq p (list x y 0))       ; (3 4 0)
(car p)                     ; 3，首项
(cdr p)                     ; (4 0)，去掉首项后剩下的表
(cadr p)                    ; 4，即 (car (cdr p))
(caddr p)                   ; 0
(nth 1 p)                   ; 4，下标从 0 开始
(length p)                  ; 3
(reverse p)                 ; (0 4 3)，p 本身未变
(cons 2 p)                  ; (2 3 4 0)
(append p '(5 6))           ; (3 4 0 5 6)
(member 4 p)                ; (4 0)，找不到返回 nil
(subst 8 4 p)               ; (3 8 0)，新值在前
```

设 `p`、`q` 为两个点。`(list p q)` 得到点表 `((3 4 0) (6 8 0))`，`(append p q)` 则把两点拆成了六个数。取第二个点的横坐标用 `(car (cadr pts))`。

`(cons 8 "房屋")` 的第二个参数不是表，结果为点对 `(8 . "房屋")`，其 `cdr` 直接是字符串 `"房屋"`。后面实体表的图层名就这样存放。

### 循环

- `while` 每轮先判断条件。适合不断要点，直到回车。
- `repeat` 给定循环次数。适合已知长度的选择集。
- `foreach` 依次取表中各项。适合已有坐标表、数字表。

```lisp
(defun readnums (/ a xs)
  (while (setq a (getreal "\n输入实数，回车结束："))
    (setq xs (cons a xs)))
  (reverse xs))
```

执行 `(setq nums (readnums))`。输入 5、0、−2，依次得到 `(5)`、`(0 5)`、`(-2 0 5)`。`setq` 返回刚输入的数，0 也会进循环。回车时返回 `nil`，退出后再颠倒一次，恢复输入顺序。

```lisp
(defun stats (xs / total prod lo hi idx pos v)
  (if xs
    (progn
      (setq total 0 prod 1 lo (car xs) hi lo idx 0 pos 0)
      (foreach v xs
        (setq total (+ total v) prod (* prod v) hi (max hi v))
        (if (< v lo) (setq lo v pos idx))
        (setq idx (1+ idx)))
      (list total prod lo hi pos))))
```

`(stats '(5 0 -2 -2))` 返回 `(1 0 -2 5 2)`，即和、积、最小值、最大值、最小值的下标。下标 2 即第 3 个。若将 `<` 改为 `<=`，得到最后一次出现的位置。最小值用首项初始化，若初始化为 0，全为正数时就会出错。

## 角度与几何运算

`sin`、`cos`、`angle`、`polar` 使用弧度。度转弧度乘 $\pi/180$，反过来乘 $180/\pi$。

```lisp
(defun rad (deg) (* deg (/ pi 180.0)))
(defun deg (a) (* a (/ 180.0 pi)))

(defun dms (a / n)
  (setq n (fix (+ 0.5 (* 3600 (abs (deg a))))))
  (list (if (< a 0) "-" "+")
        (fix (/ n 3600))
        (fix (/ (rem n 3600) 60))
        (rem n 60)))
```

`(dms (rad 60.21))` 返回 `("+" 60 12 36)`。先将角的绝对值四舍五入到整秒，再拆成度分秒，避免算出 60 秒还要进位。符号单列，可以表示 $-0^\circ30'$。反算时，先将 $60^\circ12'36''$ 写成 `(+ 60 (/ 12 60.0) (/ 36 3600.0))`，再传给 `rad`。

若只需转换显示格式，`(angtof "60.21" 0)` 将十进制度字符串转为弧度，`(angtos a 1 4)` 按度分秒输出。注意 [角度单位代码](https://help.autodesk.com/cloudhelp/2024/FRA/AutoCAD-LT-AutoLISP-Reference/files/GUID-C2D277B4-2F59-423F-9C56-E5A1DEFE0CCE.htm) 中 4 表示测量员单位（象限角），不能直接把 `60.1236` 当成度分秒输入。

```lisp
(setq p '(0 0) q '(3 4))
(distance p q)                        ; 5.0
(angle p q)                           ; 约 0.9273 rad
(polar p (angle p q) 5.0)             ; 约 (3.0 4.0)
(inters p q '(0 4) '(3 0))            ; (1.5 2.0)
(inters p q '(6 0) '(6 1))            ; nil
(inters p q '(6 0) '(6 1) nil)        ; (6.0 8.0)
```

- `angle` 求从 p 指向 q 的方向角，默认从东逆时针量。测量方位角可写成 `(rem (+ 450.0 (- (deg (angle p q)))) 360.0)`，本例约为 36.87°。
- `polar` 从起点出发，给方向和距离求终点。方向加 $\pi/2$ 得左侧垂线方向。
- `inters` 默认求两线段交点，末尾加 `nil` 求两条无限长直线的交点。
- 两点均为三维点时 `distance` 求斜距。求平距可先用 `(list (car p) (cadr p))` 取平面坐标。以下绘图均假定在世界坐标系的同一水平面上。

## 用 command 绘图

`command` 按顺序给命令行传入参数。命令名和选项要加双引号，变量直接写，空字符串 `""` 表示一次回车。`_` 使用英文命令名或选项，`.` 使用内置命令，`_non` 仅对紧跟着的一个点关闭对象捕捉，避免计算出的坐标被吸附到附近对象。

```lisp
(command "_.LINE" "_non" p "_non" q "")
(command "_.CIRCLE" "_non" p 2.0)
(command "_.MOVE" (entlast) "" "_non" p "_non" q)
```

第一行画完线仍会要求下一点，故要回车。第二行输入半径后已完成。第三行移动刚画的圆，空字符串用于**结束选择对象**，后面两点才是基点和目标点。

```lisp
(command "_.-LAYER" "_Make" "fw" "_Color" "2" "fw" "")
(getvar "CLAYER")           ; "fw"
(setvar "CECOLOR" "BYLAYER")
(setvar "PLINEGEN" 1)
```

`-LAYER` 走命令行。`getvar` 读取系统变量，`setvar` 修改变量，值的类型要匹配。临时修改设置时先保存旧值，结束时恢复。调试时若命令行仍在等选择对象，先检查是否漏传了 `""`。

### 例：不断取点并展点

```lisp
(defun markpts (/ p pts)
  (while (setq p (getpoint "\n指定点："))
    (command "_.POINT" "_non" p)
    (setq pts (cons p pts)))
  (reverse pts))
```

执行 `(setq pts (markpts))`，每次拾取都生成一个点实体。回车结束后，`pts` 中存的是坐标，删除图上的点也不会改变这个表。

### 例：两角点画矩形和内圆

已知对角点 $A(x_1,y_1)$、$C(x_2,y_2)$，另外两点为 $(x_2,y_1)$、$(x_1,y_2)$。按周界顺序连接，若先连 A、C，就画成了对角线。

```lisp
(defun c:recball (/ a b c d mid r)
  (if (and (setq a (getpoint "\n第一角点："))
           (setq c (getcorner a "\n另一角点：")))
    (progn
      (setq b (list (car c) (cadr a))
            d (list (car a) (cadr c))
            mid (polar a (angle a c) (/ (distance a c) 2.0))
            r (* 0.3 (min (distance a b) (distance a d))))
      (if (> r 0)
        (progn
          (command "_.PLINE" "_non" a "_non" b "_non" c "_non" d "_Close")
          (command "_.CIRCLE" "_non" mid r)))))
  (princ))
```

输入 `RECBALL`，给 `0,0`、`10,6`，圆心应为 `(5,3)`，半径 1.8。若要内缩 1 画内矩形，外框完成后用 `OFFSET`，距离给 1，对象给 `(entlast)`，侧向点给 `mid`。此句要放在画圆**之前**，并保证短边大于 2。

### 例：已知一条边和宽度画矩形，标注面积

设 $AB$ 为底边。沿 $AB$ 左法线分别平移 A、B 得 D、C。中心是 AC 的中点。以下使用高度为 0 的非注释性文字样式。

```lisp
(defun label-at (p h s)
  (command "_.TEXT" "_Justify" "_MC" "_non" p h 0.0 s))

(defun c:fd (/ a b h dir c d mid)
  (if (and (setq a (getpoint "\nA："))
           (setq b (getpoint a "\nB："))
           (> (distance a b) 1e-8))
    (progn
      (initget 7)
      (setq h (getdist "\n宽度：")
            dir (+ (angle a b) (/ pi 2))
            c (polar b dir h)
            d (polar a dir h)
            mid (polar a (angle a c) (/ (distance a c) 2.0)))
      (command "_.PLINE" "_non" a "_non" b "_non" c "_non" d "_Close")
      (label-at mid (/ h 5.0) (rtos (* h (distance a b)) 2 2))))
  (princ))
```

取 A 为 `(0,0)`、B 为 `(3,4)`、宽 2，左移向量为 `(-1.6,1.2)`，故 C 为 `(1.4,5.2)`，中心为 `(0.7,2.6)`，面积为 10。交换 A、B，矩形就画到另一侧。

门牌号也可复用 `label-at`。每点一次写一个数字，再将编号加 1。

```lisp
(defun c:doorno (/ n p)
  (if (setq n (getint "\n起始编号："))
    (while (setq p (getpoint "\n注记位置："))
      (label-at p 2.5 (itoa n))
      (setq n (1+ n))))
  (princ))
```

## 实体与选择集

### 从点选结果取出实体数据

先画一条直线，再逐行执行：

```lisp
(setq pick (entsel "\n选直线："))
(setq e (car pick))
(setq data (entget e))
(assoc 0 data)              ; (0 . "LINE")
(cdr (assoc 8 data))        ; 图层名
(cdr (assoc 10 data))       ; 起点坐标
(cdr (assoc 11 data))       ; 终点坐标
```

`entsel` 返回「实体名、拾取点」组成的表。拾取点是鼠标点下去的位置，未必在线上。`car` 取出的实体名相当于对象的标识，传给 `entget` 才得到实体数据表。直接回车未选中时，`pick` 为 `nil`，不能继续调用 `entget`。

`assoc` 根据每一项开头的 **DXF 组码** 查找第一项。`(assoc 10 data)` 可能为 `(10 3.0 4.0 0.0)`，用 `cdr` 去掉组码，恰好剩下一个坐标表。

| 组码 | 含义 |
| --- | --- |
| `-1`、`0`、`8` | 实体名、实体类型、图层名 |
| `1` | `TEXT` 的文字内容 |
| `2` | `INSERT` 的块名 |
| `10` | `LINE` 起点、`CIRCLE` 圆心、块插入点、轻量多段线顶点等 |
| `11` | `LINE` 终点、对齐文字的另一定位点等 |
| `40` | 圆的半径、文字的字高等 |
| `50` | 单行文字的旋转角，单位为弧度 |
| `70` | 标志位。轻量多段线最低位为 1 表示闭合 |

同一组码对不同实体含义不同，先查类型再取值。对正中对齐的 `TEXT`，若要取用户指定的对齐点，应看组码 11。以下按普通平面图处理，倾斜对象的对象坐标转世界坐标可用 `(trans p e 0)`。

`entlast` 取最后创建且未删除的主实体，`entnext` 可顺序访问后续实体。也可直接用 `entmake` 按组码建图元：

```lisp
(entmake (list '(0 . "CIRCLE") (cons 10 '(3.0 4.0 0.0)) (cons 40 2.0)))
```

### 批量选择

```lisp
(ssget)                                     ; 手动选
(ssget '((0 . "TEXT")))                     ; 手动选，只收单行文字
(ssget "_W" '(0 0) '(10 10))                ; 窗口包含
(ssget "_C" '(0 0) '(10 10))                ; 交叉选择
(ssget "_X" '((0 . "TEXT") (8 . "zj")))     ; 全图 zj 层的单行文字
(setq lay "zj")
(ssget "_X" (list '(0 . "TEXT") (cons 8 lay)))
```

过滤表中的不同条件默认同时满足。图层名由变量给出时，不能将整个表引用起来。`"_X"` 可选到屏幕外、关闭或冻结层上的对象。只统计模型空间时可再加 `(410 . "Model")`。

选择集不是普通表。`(ssadd)` 新建空选择集，`(ssadd e ss)` 加入实体，`(ssdel e ss)` 从集合移除实体，不会删除图形。`sslength` 取个数，`ssname` 按下标取实体名。`ssget` 没选到时返回 `nil`。

```lisp
(defun c:showtxt (/ ss i data)
  (if (setq ss (ssget '((0 . "TEXT"))))
    (progn
      (setq i 0)
      (repeat (sslength ss)
        (setq data (entget (ssname ss i)))
        (princ "\n")
        (princ (cdr (assoc 1 data)))
        (princ "  ")
        (princ (cdr (assoc 10 data)))
        (setq i (1+ i)))))
  (princ))
```

选中 3 个文字时，`i` 依次为 0、1、2。若把自增放到循环开头，会漏掉第一个，最后一次还会越界。按 <kbd>F2</kbd> 查看输出。

### 修改实体

例如将一个单行文字的字高改成 2.5：

```lisp
(if (and (setq pick (entsel "\n选文字："))
         (setq data (entget (car pick)))
         (= (cdr (assoc 0 data)) "TEXT"))
  (progn
    (setq old (assoc 40 data))
    (setq data (subst (cons 40 2.5) old data))
    (entmod data)))
```

`old` 是整项，如 `(40 . 3.0)`。`subst` 用新项替换旧项，返回修改后的表。**直到执行 `entmod` 才写回图形**。若改为原字高的 2 倍，新项写作 `(cons 40 (* 2.0 (cdr old)))`。

课件要求分段调整字高，并将 `H5`、`J6`、`T12` 改成「混5」「坚6」「砼12」。先单独写出转换规则，再放入选择集循环。

```lisp
(defun newheight (h)
  (cond ((and (> h 0) (< h 3)) 2.0)
        ((>= h 10) 12.5)
        ((>= h 5) 7.5)
        (T h)))

(defun newname (s / pair)
  (setq pair (assoc (strcase (substr s 1 1))
                    '(("H" . "混") ("J" . "坚") ("T" . "砼"))))
  (if pair (strcat (cdr pair) (substr s 2)) s))

(defun fixtext (lay / ss i data oldh olds)
  (setq i 0)
  (if (setq ss (ssget "_X" (list '(0 . "TEXT") (cons 8 lay))))
    (repeat (sslength ss)
      (setq data (entget (ssname ss i))
            oldh (assoc 40 data)
            olds (assoc 1 data)
            data (subst (cons 40 (newheight (cdr oldh))) oldh data)
            data (subst (cons 1 (newname (cdr olds))) olds data))
      (entmod data)
      (setq i (1+ i))))
  (princ))
```

在练习图的可编辑图层上执行 `(fixtext "zj")`。题目没有规定 $3\le h<5$ 如何处理，故保留原值。先判断大于等于 10，再判断大于等于 5，否则 10 也会被改为 7.5。

## 多段线与面积

### 提取顶点和坐标范围

`LWPOLYLINE` 每个顶点都有一个组码 10。`assoc` 只能找到第一个，要遍历整张实体表。

```lisp
(defun vertices (e / item pts)
  (foreach item (entget e)
    (if (= (car item) 10)
      (setq pts (cons (cdr item) pts))))
  (reverse pts))

(defun bounds (pts / xs ys)
  (setq xs (mapcar 'car pts) ys (mapcar 'cadr pts))
  (list (apply 'min xs) (apply 'min ys)
        (apply 'max xs) (apply 'max ys)))
```

选一条直线段组成的轻量多段线，执行 `(setq e (car (entsel)))`，再执行 `(bounds (vertices e))`。`mapcar` 对每个点取横、纵坐标，`apply` 将一列数作为参数传给函数。例如 `(apply 'max '(3 7 4))` 等价于 `(max 3 7 4)`。

`(reverse (vertices e))` 得到逆序点表，原实体方向不变。只需反向可用 `REVERSE`。按逆序点表重画时，注意保留闭合状态。圆弧段还涉及凸度（组码 42），只取顶点会把弧变成弦，坐标范围也可能偏小。

### 三角形、四边形的周长、面积与重心

按边界顺序给出各点，最后一点再连回第一点。令 $k_i=x_i y_{i+1}-x_{i+1}y_i$，则

$$
S=\frac12\left|\sum k_i\right|,\qquad
x_G=\frac{\sum(x_i+x_{i+1})k_i}{3\sum k_i},\qquad
y_G=\frac{\sum(y_i+y_{i+1})k_i}{3\sum k_i}.
$$

重心公式的分母保留正负号。三角形可直接平均三个顶点，普通四边形的顶点平均值未必是面积重心。

```lisp
(defun polyinfo (pts / a b k twice sx sy len)
  (setq a (last pts)
        twice 0.0 sx 0.0 sy 0.0 len 0.0)
  (foreach b pts
    (setq k (- (* (car a) (cadr b)) (* (car b) (cadr a)))
          twice (+ twice k)
          sx (+ sx (* (+ (car a) (car b)) k))
          sy (+ sy (* (+ (cadr a) (cadr b)) k))
          len (+ len (distance a b))
          a b))
  (if (not (equal twice 0.0 1e-10))
    (list len (/ (abs twice) 2.0)
          (list (/ sx (* 3 twice)) (/ sy (* 3 twice))))))
```

`a` 初值为最后一点，第一轮就计算末点到首点的边。每轮末尾把当前点交给 `a`，下一轮便可取到相邻两点。

```lisp
(setq pts '((0 0) (4 0) (4 3)))
(polyinfo pts)               ; (12.0 6.0 (2.66667 1.0))
(polyinfo (reverse pts))     ; 结果相同
```

对无自交、无圆弧的平面多边形，可复用前面的 `label-at`，依次画边、闭合、注记。凹多边形重心可能在外部，必要时另选注记位置。

```lisp
(defun drawpoly (pts / info p)
  (if (setq info (polyinfo pts))
    (progn
      (command "_.PLINE")
      (foreach p pts (command "_non" p))
      (command "_Close")
      (label-at (caddr info) 0.3
        (strcat "L=" (rtos (car info) 2 2)
                " S=" (rtos (cadr info) 2 2)))))
  (princ))
```

执行 `(drawpoly '((0 0) (8 0) (8 6) (0 6)))`，得周长 28、面积 48，标注位置为 `(4,3)`。

### 统计某层的多段线和圆面积

直接调用 `AREA` 的对象选项，再读取同名系统变量，可计入多段线中的圆弧。以下只统计模型空间，执行时也应在模型空间。

```lisp
(defun sumarea (lay / ss i e data sp sc)
  (setq i 0 sp 0.0 sc 0.0)
  (if (setq ss (ssget "_X" (list '(0 . "LWPOLYLINE,CIRCLE")
                                 '(410 . "Model") (cons 8 lay))))
    (repeat (sslength ss)
      (setq e (ssname ss i) data (entget e))
      (cond
        ((= (cdr (assoc 0 data)) "CIRCLE")
         (setq sc (+ sc (* pi (expt (cdr (assoc 40 data)) 2)))))
        ((= 1 (logand 1 (cdr (assoc 70 data))))
         (command "_.AREA" "_Object" e)
         (setq sp (+ sp (getvar "AREA")))))
      (setq i (1+ i))))
  (list sp sc (+ sp sc)))
```

`logand` 按位与。闭合标志 1 和连续线型标志 128 可同时存在，此时组码 70 为 129，直接判断是否等于 1 会漏算。

在 `fw` 层画一个闭合的 `4×3` 矩形、一个半径为 1 的圆、一条折线。`(sumarea "fw")` 应返回约 `(12.0 3.14159 15.14159)`。相交部分会重复计数。要求地块内房屋实际占地时，跨界房屋须先与地块取交集，重叠部分再取并集。

## 文件读写

`open` 返回文件描述符，`"r"` 读，`"w"` 覆盖写，`"a"` 追加。`read-line` 每次读一行，文件结束返回 `nil`。`write-line` 写入一行并换行，最后要 `close`。路径可用 `"D:/cad/pts.txt"` 或 `"D:\\cad\\pts.txt"`。

### 例：选择一个块，导出同层块名和坐标

```lisp
(defun c:bb (/ pick data lay ss path fp i p)
  (if (and (setq pick (entsel "\n选一个块："))
           (setq data (entget (car pick)))
           (= (cdr (assoc 0 data)) "INSERT")
           (setq lay (cdr (assoc 8 data)))
           (setq ss (ssget "_X" (list '(0 . "INSERT") (cons 8 lay))))
           (setq path (getfiled "输出文件" "blocks.txt" "txt" 1))
           (setq fp (open path "w")))
    (progn
      (setq i 0)
      (repeat (sslength ss)
        (setq data (entget (ssname ss i)) p (cdr (assoc 10 data)))
        (write-line
          (strcat (cdr (assoc 2 data)) ","
                  (rtos (car p) 2 3) "," (rtos (cadr p) 2 3)) fp)
        (setq i (1+ i)))
      (close fp)
      (princ (strcat "\n已导出 " (itoa i) " 个块。"))))
  (princ))
```

示例输出 `KZD,5000.123,3000.456`，依次为块名、CAD 横坐标、纵坐标。要导出测量坐标 $X,Y$，交换后两列。筛选条件只有类型和图层，同层不同名的块也会输出。若只要同名块，再加组码 2 的条件。

改成导出同层单行文字时，两处 `"INSERT"` 改为 `"TEXT"`，组码 2 改成 1，定位点按文字对齐方式选用。若内容本身含逗号，可改用制表符 `"\t"` 分隔。

### 例：读坐标文件展点

约定每行仅含 `点号,X,Y`，无表头，坐标是十进制数，按测量坐标顺序排列。以下读取前要先确认文件格式，`atof` 不能可靠识别错误字段。

```text
K1,3000,5000
K2,3004,5003
```

```lisp
(defun c:plotpts (/ path fp line i j x y)
  (if (and (setq path (getfiled "坐标文件" "" "txt" 0))
           (setq fp (open path "r")))
    (progn
      (while (setq line (read-line fp))
        (if (and (setq i (vl-string-search "," line))
                 (setq j (vl-string-search "," line (1+ i)))
                 (> j (1+ i)) (> (strlen line) (1+ j)))
          (progn
            (setq x (atof (substr line (+ i 2) (- j i 1)))
                  y (atof (substr line (+ j 2))))
            (command "_.POINT" "_non" (list y x)))))
      (close fp)))
  (princ))
```

`vl-string-search` 下标从 0 开始，`substr` 从 1 开始。第一行中两个逗号下标为 2、7，故 X 从第 4 个字符开始，取 4 个字符。展点后执行 `ZOOM` → `E`，用 `DIST` 捕捉两点，平距应为 5。

## 对话框

DCL 文件描述界面，LISP 程序负责取值和执行操作。例：弹出对话框输入半径，确定后在图上指定圆心。

将下列内容保存为 `circle.dcl`：

```text
circle_box : dialog {
  label = "Circle";
  : edit_box { label = "Radius"; key = "radius"; value = "2.5"; }
  ok_cancel;
}
```

```lisp
(defun c:dcircle (/ file id r ok p)
  (if (and (setq file (getfiled "选择 circle.dcl" "" "dcl" 0))
           (> (setq id (load_dialog file)) 0))
    (progn
      (if (new_dialog "circle_box" id)
        (progn
          (action_tile "accept"
            "(setq r (atof (get_tile \"radius\")))(done_dialog 1)")
          (action_tile "cancel" "(done_dialog 0)")
          (setq ok (start_dialog))))
      (unload_dialog id)
      (if (and (= ok 1) (> r 0) (setq p (getpoint "\n圆心：")))
        (command "_.CIRCLE" "_non" p r))))
  (princ))
```

`new_dialog` 用对话框名，`get_tile` 用控件的 `key`，返回字符串。按确定时先取值，再用 `done_dialog` 结束对话框。`start_dialog` 返回 1 后才进入绘图步骤。

更多练习见 [AutoLISP 期末复习题](./3.2-AutoLISP期末复习题.md)。
