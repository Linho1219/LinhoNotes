# AutoLISP 编程笔记

> [!caution]
> 
> 整理中，本页含未经人类审编的 LLM 生成初稿。

打开一张练习图，在命令行输入 `(+ 3 4)`，回车。如果看到 `7`，你已经运行了第一句 AutoLISP。下一步是把 3 和 4 换成两点的坐标差，把算出的距离写到图上。再往后，点一下房屋，程序就能找出同层的所有房屋，改注记、算面积、导出坐标。

本篇按《AutoLisp 编程在测绘中应用》2026 年课件第 1～11 章展开，穿插 [期末复习题](./3-期末复习题/3.2-AutoLISP期末复习题.md) 的变式。先学会画图和读实体，再看文件和统计。只写了演示标题的内容用自编小例子说明。

**练习环境**用 Windows 桌面 AutoCAD，在模型空间、世界坐标系、俯视图、零标高下练二维图，长度单位统一。先按 [绘图操作](./1-绘图操作.md) 练过 `PLINE`、`TEXT` 和 `AREA` 会容易很多。批量修改前另存练习副本。

**第一次读**，先跑通 `TEST34`，再做 `MYREC` 和 `SHOWTXT`。这三题依次练输入和计算、画图、读取已有对象。**第二次练**，按下面的表回查作业。函数名带括号时要给参数，大写命令名可以直接敲。

| 课件作业 | 题目要求 | 从哪里下手 |
| --- | --- | --- |
| 1、2 | 翻译公式、按标志运算 | [`(f4 3 4)`](#把公式翻译成程序)、[`(f5 2 3 4)`](#让程序选择和重复) |
| 3、4 | 矩形加圆、连续取点 | [`MYREC`、`(pick-pts)`](#连续取点与矩形加圆) |
| 5、6 | 多边形周长、面积和标注 | [`quad4`、`tri3` 和 `FD`](#三角形、四边形和任意方向的房屋) |
| 7、8 | 分类累加、最小值和位置 | [`SUM` 和 `min-pos`](#三种循环各用一次) |
| 9 | 显示所选文字和坐标 | [`SHOWTXT`](#从一条注记读到整层数据) |
| 10、11 | 多段线范围和面重心 | [`bounds` 和 `centroid`](#多段线的顶点、范围和重心) |
| 12 和附加题 | 同层导出、读文件展点 | [`BB`、`TT` 和 `PLOTPTS`](#坐标文件的导出与展点) |
| 13、14、15 | 改字高、换前缀、面积分类 | [`fix-height`、`fix-name` 和 `layer-areas`](#成批修改与统计) |
| 16 | 对话框 | [`DLGAREA`](#对话框入门) |

## 第一个自己写的命令

### 写在哪里，怎么运行

1. 用纯文本编辑器新建 `practice.lsp`。也可用课件提到的 `VLIDE` 或已配置的代码编辑器。确认文件扩展名不是 `.lsp.txt`，使用英文半角括号、双引号和单引号。
2. 把下面的代码粘进去并保存。输入 `APPLOAD`，加载自己刚保存的文件，确认提示成功。若被限制，检查文件位置和可信路径。改完代码要**保存、重新加载、再运行**，切换到另一张图时也要确认是否已加载。
3. 回到 CAD 命令行输入 `TEST34`，依次键入 `0,0` 和 `3,4`。应看到 `D = 5.00`，末尾零可能受图形设置影响。再试一次，直接回车跳过第一点，程序应安静退出。

```lisp
(defun c:test34 (/ a b d)
  (if (and (setq a (getpoint "\nFirst point: "))
           (setq b (getpoint a "\nNext point: ")))
    (progn
      (setq d (distance a b))
      (princ (strcat "\nD = " (rtos d 2 2)))))
  (princ))
```

先从内向外读。`getpoint` 让你点一下，返回坐标。`setq` 把结果存进 `a`，同时把这个结果交给 `and`。如果第一点没有取到，结果是 `nil`，后面的第二点就不再问。两次都成功，`if` 才执行 `progn` 里打包的两件事，先算距离，再拼出文字显示。最后空的 `(princ)` 让命令结束时不多显示一个返回值。

本篇可以把**所有以 `defun` 开始的代码块按顺序**追加到同一个文件，每段只加一次。其余短表达式在命令行逐条试。后面复用的小函数要一起加载。代码里分号到行尾是注释，手敲单句时只输注释前面的部分。

### 题目说「函数」还是「命令」

```lisp
(defun hyp (x y / s)
  (setq s (+ (* x x) (* y y)))
  (sqrt s))
```

输入 `(hyp 3 4)`，返回 5.0。再输入 `(* 2 (hyp 3 4))`，结果 10.0。`defun` 后面是名字，`x y` 是调用者给的参数，斜杠两侧留空格，后面是用完即释放的局部变量。没有参数和局部变量也要写 `()`。

- 「编写函数，参数为两数，返回……」用 `(defun hyp (x y / s) ...)`。最后一个表达式的值就是返回值。若最后加空 `(princ)`，调用者就拿不到数值了。
- 「编写命令，向用户要两个点」用 `(defun c:test34 (/ a b d) ...)`。直接键入 `TEST34`，或者在程序里调用 `(c:test34)`。命令通常自己问用户要输入。
- 在命令行执行 `(setq x 3 y 4)`，再输 `!x` 可看全局变量。函数结束后不能靠 `!s` 查看它内部的局部变量。调试时可在计算后临时加 `(print s)`。

## 把公式翻译成程序

### 每对括号里先写运算符

课件第 3～15 页。把 $2(x+4)(x-2)$ 拆成 `(+ x 4)`、`(- x 2)` 两项，再用 `(* 2 (+ x 4) (- x 2))` 合起来。括号表示调用，不能像数学式那样随意给变量套一层，`(x)` 会被当成调用名为 x 的函数。

```lisp
(+ 2 3 4)             ; 9
(- 10 3 2)            ; 5
(/ 2 3)               ; 0，整数除法
(/ 2 3.0)             ; 约 0.666667
(fix -2.9)            ; -2，向零截断
(expt 2 3)            ; 8
(abs (- 3 8))         ; 5
```

作业 1 的式子是 $\sqrt{x^2+y^2}+2x+3xy-x-2y$。先把正项相加，再依次减掉两项。复用前面的 `hyp`。

```lisp
(defun f4 (x y)
  (- (+ (hyp x y) (* 2 x) (* 3 x y)) x (* 2 y)))
```

`(f4 3 4)` 应得 36。若数字不对，先试 `(hyp 3 4)`，再单算 `(* 3 3 4)`，最后检查减号包住了哪几项。

### 度、弧度和度分秒

`sin`、`cos` 的输入及 `atan` 的返回值用弧度。`pi` 是内置圆周率。`(sin 30)` 把 30 当成弧度，求 30° 的正弦要写 `(sin (d2h 30))`。带两个参数的 `(atan dy dx)` 可根据两个增量判断象限。

```lisp
(defun d2h (deg) (* pi (/ deg 180.0)))
(defun h2d (rad) (* 180.0 (/ rad pi)))

(defun dms2h (d m s)
  (d2h (+ d (/ m 60.0) (/ s 3600.0))))

(defun h2dms (rad / total d m s)
  (setq total (fix (+ 0.5 (* 3600.0 (h2d rad))))
        d (fix (/ total 3600.0))
        m (fix (/ (rem total 3600) 60.0))
        s (rem total 60))
  (list d m s))
```

这里约定非负角，秒四舍五入到整数。`rem` 取余数。先把整个角化为总秒数再拆，59.8 秒进到下一分时就不会写成 60 秒。`(h2dms (dms2h 60 12 36))` 得 `(60 12 36)`。题目要求截秒时去掉 `+ 0.5` 的舍入步骤。

同一个角有三种常见写法。60°12′36″ 的十进制度是 $60+12/60+36/3600=60.21$。按课件约定把度分秒拼成数字则是 $60+12/100+36/10000=60.1236$。后者不能直接参加三角函数运算。

```lisp
(defun dms-text (rad / v)
  (setq v (h2dms rad))
  (strcat (itoa (car v)) "°" (itoa (cadr v)) "'"
          (itoa (caddr v)) "\""))
```

`(princ (dms-text (/ pi 2)))` 显示 90°0′0″。也可以用 `(angtof "60.21" 0)` 把十进制度字符串转为弧度，`(angtos rad 1 4)` 按度分秒输出字符串。注意 [Autodesk 角度格式代码](https://help.autodesk.com/view/ACD/2026/ENU/?caas=caas%2Fdocumentation%2FCIV3D%2F2014%2FENU%2FfilesACD%2FGUID-C2D277B4-2F59-423F-9C56-E5A1DEFE0CCE-htm.html) 中 4 指测量象限角格式，不能把它当作课件中自定义的 `DD.MMSS`。

## 让程序选择和重复

### 输入的东西是什么类型

课件第 16～25 页。数字 `5` 能乘 2，字符串 `"5"` 能和前缀 `"M"` 拼接。遇到参数类型错误，先试 `(type 5)`、`(type "5")`、`(type '(3 4))`，依次是 `INT`、`STR`、`LIST`。

| 任务 | 写法 | 得到什么 |
| --- | --- | --- |
| 要整数、实数 | `(getint "\nN: ")`、`(getreal "\nH: ")` | 点号步长、字高等数值 |
| 要文字 | `(getstring T "\nName: ")` | 可含空格的字符串，空输入可能是 `""` |
| 要点或对角点 | `(getpoint)`、`(getcorner a "\nCorner: ")` | 点表，后者以前一点 a 拉矩形框 |
| 要距离、角度 | `(getdist a)`、`(getangle a)` | 可键入或点取，角度返回弧度 |
| 选文件 | `(getfiled "Input" "" "txt" 0)` | 路径字符串，取消返回 `nil` |
| 读数字 | `(atoi "12")`、`(atof "3.14")`、`(float 2)` | 整数、实数、实数 |
| 数字变文字 | `(itoa 12)`、`(rtos 3.14159 2 2)` | `"12"`、`"3.14"`，后两参数是十进制模式和小数位数 |

`princ` 适合显示结果，`"\n"` 换行，`"\t"` 制表。`prin1` 会把字符串的引号等也打印出来，`print` 还会另起一行。想限制输入，可在下一次 `getdist` 前写 `(initget 6)`，禁止 0 和负数，仍允许空回车。

### 两条路用 if，多条路用 cond

比较用 `=`、`/=`、`<`、`<=`、`>`、`>=`，组合用 `and`、`or`、`not`。`nil` 为假，**0 也是真**。比较计算出来的两个实数可用 `(equal a b 1e-8)` 留一点误差。

`(if 条件 真时做的事 假时做的事)` 每个分支只能占一个位置，所以第一段程序把两句装进 `progn`。`cond` 从上到下，第一个条件为真就执行该分支并结束，一支里可以写多句。末支 `T` 用来兜底。

作业 2 要按标志做四则运算。下面既显示算式又返回数值，分母为 0 或标志错误时返回 `nil`。

```lisp
(defun f5 (x y flag / op ans)
  (cond
    ((= flag 1) (setq op "+" ans (+ x y)))
    ((= flag 2) (setq op "-" ans (- x y)))
    ((= flag 3) (setq op "*" ans (* x y)))
    ((and (= flag 4) (/= y 0))
     (setq op "/" ans (/ (float x) y)))
    (T (princ "\nInvalid flag or divisor.")))
  (if ans
    (princ (strcat "\n" (rtos x 2 4) op (rtos y 2 4)
                   "=" (rtos ans 2 4) "\n")))
  ans)
```

试 `(f5 2 3 4)`、`(f5 2 2 2)` 和 `(f5 2 0 4)`。第二个结果为 0，仍会输出。命令行还会回显函数返回值，所以算式后可能又看到一次数字。

### 表就是一组排好顺序的值

课件第 26～34 页。一个点可写成 `(3 4 0)` 这三个数构成的表。直接在命令行输入它会尝试执行 3。固定数据前加单引号，含变量的数据用 `list` 求值。

```lisp
(setq x 3 y 4)
(setq p (list x y 0))   ; (3 4 0)
'(x y 0)                ; (X Y 0)，保留符号
(car p)                 ; 3
(cdr p)                 ; (4 0)
(cadr p)                ; 4，即 (car (cdr p))
(caddr p)               ; 0
(nth 1 p)               ; 4，序号从 0 起
(last p)                ; 0
(length p)              ; 3
(cons 1 '(2 3))         ; (1 2 3)
(append '(1 2) '(3 4))  ; (1 2 3 4)
(reverse '(1 2 3))      ; (3 2 1)
(subst 9 2 '(1 2 2))    ; (1 9 9)
```

最容易混的是 `(cdr '(3 4))` 得 `(4)`，仍是表。`(cdr '(3 . 4))` 才得数字 4，因为 `(cons 3 4)` 构成的是点对。稍后你会看到 `(8 . "FW")` 这样的点对保存图层名，`(10 3 4 0)` 这样的表保存坐标。

### 三种循环各用一次

课件第 49～57 页。次数未知用 `while`，有现成的表用 `foreach`，已知次数用 `repeat`。作业 7 不断输入整数，回车结束。`setq` 返回刚输入的值，输入 0 仍会继续问。

```lisp
(defun c:sum (/ n pos neg)
  (setq pos 0 neg 0)
  (while (setq n (getint "\nInteger <end>: "))
    (if (> n 0)
      (setq pos (+ pos n))
      (setq neg (+ neg n))))
  (princ (list pos neg))
  (princ))

(defun product-of (xs / acc v)
  (setq acc 1)
  (foreach v xs (setq acc (* acc v)))
  acc)

(defun min-pos (xs / best k i v)
  (if xs
    (progn
      (setq best (car xs) k 1 i 0)
      (repeat (length xs)
        (setq v (nth i xs))
        (if (< v best) (setq best v k (1+ i)))
        (setq i (1+ i)))
      (list best k))))
```

运行 `SUM` 输入 3、−2、0、5、−1、回车，应得 `(8 -3)`。`(product-of '(2 3 4))` 得 24，累乘从 1 起。作业 8 的 `(min-pos '(7 2 6 2))` 得 `(2 2)`，表示最小值 2 在第 2 位首次出现。程序里 `i` 从 0 起，报给人看要加 1。把 `<` 换成 `<=` 就会保留最后一次出现的位置。

变式「向用户要一串实数并返回表」可用下面的函数。手推输入 3、5 后，`xs` 依次变成 `(3)`、`(5 3)`，最后倒一次才恢复输入顺序。

```lisp
(defun read-nums (/ xs v)
  (while (setq v (getreal "\nNumber <end>: "))
    (setq xs (cons v xs)))
  (reverse xs))
```

## 从手画到程序画

### 把每次回答提示的内容写进 command

课件第 35～48 页。手画一条线要依次回答「什么命令、起点、终点、还画吗」。下面几句在空图里逐句执行。`"_non"` 是一次性的「无捕捉」，防止程序算好的点被附近图形吸走，手动选点时仍然可以正常捕捉。

```lisp
(setq a '(0 0) b '(12 0) c '(12 8))
(command "_.LINE" "_non" a "_non" b "")
(command "_.CIRCLE" "_non" b 2.4)
(command "_.PLINE" "_non" a "_non" b "_non" c "_Close")
(setq e (entlast))
(command "_.MOVE" e "" "_non" '(0 0) "_non" '(20 0))
```

`_.` 中下划线表示使用英文全名，点号表示使用内置命令。`""` 相当于空回车。第一句画线后还在等下一点，所以要结束；圆收到半径、多段线收到闭合选项就画完了。`MOVE` 中间的 `""` 用来结束选择，后面才是基点和目标点。变量 `a` 不加引号，加双引号就成了字母串。

图层也可以这样操作。先在空图试，`-LAYER` 的减号让它走命令行。下面先记住当前层，新建并切换到红色 `ZD` 层，画点，再切回原层。

```lisp
(setq oldlay (getvar "CLAYER"))
(command "_.-LAYER" "_Make" "ZD" "_Color" "1" "ZD" "")
(command "_.POINT" "_non" '(5 5))
(setvar "CLAYER" oldlay)
```

`getvar` 读设置，`setvar` 写设置。`OSMODE` 管运行对象捕捉，`CMDECHO` 管命令回显，`CECOLOR` 管新对象颜色，`PDMODE` 管点外观，`PLINEGEN` 管新多段线线型生成。调试时保留回显。若程序改变设置，要在正常结束和中断时都恢复。下面练习多数只用单次 `_non`。

### 连续取点与矩形加圆

作业 4 只需把 `read-nums` 的 `getreal` 换成 `getpoint`，再加一句画点。输入 `(setq pts (pick-pts))`，每点一次就生成一个点，最后回车得到点表。`(draw-ring pts)` 负责按原顺序连成闭合边界，至少给三个不同且不共线的点。

```lisp
(defun pick-pts (/ p pts)
  (while (setq p (getpoint "\nPoint <end>: "))
    (command "_.POINT" "_non" p)
    (setq pts (cons p pts)))
  (reverse pts))

(defun draw-ring (pts / p)
  (if (>= (length pts) 3)
    (progn
      (command "_.PLINE")
      (foreach p pts (command "_non" p))
      (command "_Close")
      (entlast))))

(defun mid2 (a b)
  (list (/ (+ (car a) (car b)) 2.0)
        (/ (+ (cadr a) (cadr b)) 2.0)))
```

作业 3 只给矩形对角 A、C。其余两角 B、D 各拿一个横坐标、一个纵坐标，沿边界走 A、B、C、D。若写成 A、C、B、D 就会出现交叉。用 `abs` 让从右上往左下拉框时也能得到正边长。

```lisp
(defun c:myrec (/ a b c d w h)
  (if (and (setq a (getpoint "\nA: "))
           (setq c (getcorner a "\nC: ")))
    (progn
      (setq b (list (car c) (cadr a))
            d (list (car a) (cadr c))
            w (abs (- (car a) (car c)))
            h (abs (- (cadr a) (cadr c))))
      (if (> (min w h) 0)
        (progn
          (draw-ring (list a b c d))
          (command "_.CIRCLE" "_non" (mid2 a c) (* 0.3 (min w h))))
        (princ "\nZero side."))))
  (princ))
```

运行 `MYREC`，取 (15,25)、(27,33)，圆心 (21,29)，半径 2.4。要改成复习题的内矩形，先求中心 O。分别取 A、B、C、D 和 O 的中点作为四个新角，依次交给 `draw-ring`，内矩形长宽恰好减半。再用两次 `LINE` 连相对的新角。要让对角线为红色，可在每次画完后用 `(command "_.CHPROP" (entlast) "" "_Color" "1" "")`。

### 先找方向，再算新点

课件第 52～55 页。假设线段从 `a` 到 `b`。

| 函数 | 返回值 | 心算检查 |
| --- | --- | --- |
| `(distance a b)` | 两点距离，两个三维点会算入高差 | (0,0) 到 (3,4) 为 5 |
| `(angle a b)` | 连线在平面上的方向角，弧度 | 正东为 0，正北为 π/2 |
| `(polar a ang len)` | 从 a 按方向 ang 走 len 得到的点 | 原点向北走 5，约为 (0,5) |
| `(inters a b c d)` | AB、CD 两段的交点，无交点为 `nil` | 末尾再加 `nil` 允许延长求交 |

例如 `(inters '(1 1) '(3 3) '(4 1) '(4 2))` 得 `nil`，在最后一个右括号前加 `nil` 得 (4,4)。若要从默认 CAD 方向角得到北起顺时针的测量方位角，可算 `(rem (+ 450.0 (- (h2d (angle a b)))) 360.0)`，先用东、南、西、北四个方向检查。

### 三角形、四边形和任意方向的房屋

先解决「标在哪里、怎么标」。固定字高为 0 的普通非注释性文字样式下，下面这句等价于手动选 `TEXT`、对正、正中、给点、给字高、给角度、填内容。这里传入的数值角度用弧度。若课堂环境的文字命令提示不同，按 `F2` 对照。

```lisp
(defun note-at (p h ang txt)
  (command "_.TEXT" "_Justify" "_MC" "_non" p h ang txt))

(defun edge-note (a b / len)
  (setq len (distance a b))
  (if (> len 0)
    (note-at (mid2 a b) (/ len 30.0) (angle a b) (rtos len 2 2))))
```

先试 `(edge-note '(0 0) '(3 4))`，应在 (1.5,2) 看到沿斜边放置的长度。换起终点会让字反向。想让数字离开边线，可把中点沿垂线方向稍移，再传给 `note-at`。

作业 5、6 需要画封闭轮廓并求面积和周长。把刚生成的实体名交给 `AREA` 的对象选项，立即读取两个系统变量。最后返回 `(面积 周长)`，便于继续计算。

```lisp
(defun measure-ring (pts center / e ar per h)
  (if (setq e (draw-ring pts))
    (progn
      (command "_.AREA" "_Object" e)
      (setq ar (getvar "AREA") per (getvar "PERIMETER")
            h (/ per 60.0))
      (note-at (polar center (/ pi 2) h) h 0.0
               (strcat "S=" (rtos ar 2 2)))
      (note-at (polar center (- (/ pi 2)) h) h 0.0
               (strcat "P=" (rtos per 2 2)))
      (list ar per))))

(defun tri3 (a b c / center)
  (setq center (list (/ (+ (car a) (car b) (car c)) 3.0)
                     (/ (+ (cadr a) (cadr b) (cadr c)) 3.0)))
  (measure-ring (list a b c) center))

(defun quad4 (a b c d)
  (measure-ring (list a b c d) (mid2 (mid2 a c) (mid2 b d))))
```

在空图分别试 `(tri3 '(0 0) '(3 0) '(0 4))` 和 `(quad4 '(10 0) '(22 0) '(22 8) '(10 8))`。前者应得 `(6.0 12.0)`，后者应得 `(96.0 40.0)`。四边形按边界顺序给点，这里用四顶点平均值作排字参考点，适合凸四边形。凹多边形可能需要手动选内部点，真实面重心后面另算。

如果题目给的是**一条底边和宽度**，不能再交换横纵坐标。沿 AB 的左法线把 A、B 分别推过去得到 D、C。左转 90° 就是方向角加 π/2。

```lisp
(defun c:fd (/ a b h ang c d)
  (if (and (setq a (getpoint "\nA: "))
           (setq b (getpoint a "\nB: "))
           (> (distance a b) 0.0)
           (setq h (getdist b "\nWidth: "))
           (> h 0))
    (progn
      (setq ang (+ (angle a b) (/ pi 2))
            d (polar a ang h)
            c (polar b ang h))
      (quad4 a b c d)))
  (princ))
```

`FD` 取 (0,0)、(3,4)，宽 2，应得面积 10、周长 14。房屋在另一侧时，调换 A、B 或把加 90° 改为减 90°。

### 连续标门牌号

把循环的「取点」留下，把里面的「画点」换成「写字、递增」。`itoa` 需要整数，`strcat` 只接收字符串，所以先转再拼。

```lisp
(defun c:house-no (/ n step h p)
  (if (and (setq n (getint "\nStart: "))
           (setq step (getint "\nStep: "))
           (setq h (getreal "\nHeight: ")) (> h 0))
    (while (setq p (getpoint "\nLocation <end>: "))
      (note-at p h 0.0 (strcat "M" (itoa n)))
      (setq n (+ n step))))
  (princ))
```

输入起号 1、步长 2、字高 1，连续点三次再回车，应留下 M1、M3、M5 三个独立的 `TEXT`。留着它们做下面的实验。

## 从一条注记读到整层数据

### 实体名、实体表和组码

课件第 58～65 页。依次执行下面几句，第一句点选 M1。实体名是 CAD 用来找到某个对象的标识，实体表是这个对象的属性记录。

```lisp
(setq hit (entsel "\nPick M1: "))
(setq e (car hit))
(setq data (entget e))
(assoc 0 data)
(cdr (assoc 0 data))
(cdr (assoc 1 data))
(cdr (assoc 10 data))
```

`entsel` 成功时返回「实体名、鼠标拾取点」组成的表。`(cadr hit)` 是鼠标点的位置，不能拿它代替注记定位点。`entget` 需要实体名。`assoc` 找到第一个对应编号的条目，`cdr` 去掉编号。例如 `(0 . "TEXT")` 变成 `"TEXT"`，`(10 2.0 3.0 0.0)` 变成坐标表。

| 组码 | 常见含义 |
| --- | --- |
| `-1`、`0`、`8` | 实体名、类型、图层 |
| `1`、`2` | `TEXT` 的文字内容、`INSERT` 的块名 |
| `10`、`11` | `LINE` 起终点。圆的 10 是圆心，块的 10 是插入点 |
| `40` | `CIRCLE` 半径，`TEXT` 字高。必须先看类型 |
| `62`、`70` | 颜色索引可能缺省。轻量多段线的 70 是标志位，最低位表示闭合 |
| `410` | 所属布局名，可用于限制模型空间 |

把常用的取值过程封装为 `field-of`。按 [TEXT 的 DXF 说明](https://help.autodesk.com/cloudhelp/2024/ENU/AutoCAD-DXF/files/GUID-62E5383D-8A14-47B4-BFC4-35824CAE8363.htm)，普通左基线文字取 10，正中对齐文字的定位点要取 11。对齐、布满模式有两个端点，若题目要完整基线需两点都读。

```lisp
(defun field-of (code data) (cdr (assoc code data)))

(defun label-pt (data)
  (if (and (= (field-of 0 data) "TEXT")
           (or (not (member (field-of 72 data) '(nil 0)))
               (not (member (field-of 73 data) '(nil 0))))
           (assoc 11 data))
    (field-of 11 data)
    (field-of 10 data)))
```

`entlast` 取最近生成的主实体，`entnext` 可沿数据库向后找，也可能遇到子实体。还可以直接造一份记录给 `entmake`。例如下式在 (10,20) 画半径 5 的绿色圆，成功后用 `(entget (entlast))` 观察系统补了哪些字段。

```lisp
(entmake '((0 . "CIRCLE") (62 . 3) (10 10.0 20.0 0.0) (40 . 5.0)))
```

### 筛选范围决定要处理谁

课件第 66～71、79～80 页。`ssget` 返回一个选择集或 `nil`。集合用 `sslength` 计数、`ssname` 逐个取实体名。它不是普通点表，不能直接用 `car` 取第一个对象。

```lisp
(ssget)
(ssget '((0 . "TEXT")))
(ssget "_W" '(0 0) '(40 30))
(ssget "_C" '(0 0) '(40 30))
(setq lay "FW")
(ssget "_X" (list (cons 8 lay) (cons 0 "TEXT") (cons 410 "Model")))
```

依次表示手选、手选且只收单行文字、窗口包含、窗口交叉、全库搜索后只收模型中 FW 层单行文字。`_X` 可能找到屏幕外或关闭图层里的对象。`_WP`、`_CP`、`_F` 后接点表；`_P` 取上次选择集。要自己建集合，用 `(setq ss (ssadd))`，再 `(ssadd e ss)` 或 `(ssdel e ss)`。从集合移除不会从图上删除。

为什么最后一句不用单引号包住整张表？因为 `lay` 是变量，要用 `cons` 得到 `(8 . "FW")`。不同组码之间默认同时满足。同一组码允许多个类型时可以写 `(cons 0 "CIRCLE,LWPOLYLINE")`。

### 作业 9 的遍历过程

```lisp
(defun on-layer (lay kinds)
  (ssget "_X" (list (cons 8 lay) (cons 0 kinds) (cons 410 "Model"))))

(defun c:showtxt (/ ss i e data)
  (if (setq ss (ssget '((0 . "TEXT"))))
    (progn
      (setq i 0)
      (repeat (sslength ss)
        (setq e (ssname ss i) data (entget e))
        (princ "\n")
        (princ (field-of 1 data))
        (princ "  ")
        (princ (label-pt data))
        (setq i (1+ i))))
    (princ "\nNo TEXT."))
  (princ))
```

运行 `SHOWTXT`，把刚才的三个门牌和圆一起框住。过滤后长度为 3，`i` 依次取 0、1、2，圆不会输出。若要处理指定层，把 `(ssget '((0 . "TEXT")))` 换成 `(on-layer "ZJ" "TEXT")`。若要处理块，同时将类型换为 `"INSERT"`，内容组码换为 2。注意复习题末尾的 `(ssname i)` 少了选择集，完整写法是 `(ssname ss i)`。

## 多段线的顶点、范围和重心

### 为什么不能只用一次 assoc

课件第 71～72 页。先用 `PLINE` 沿 (0,0)、(4,0)、(4,2)、(0,2) 画一圈，选 `C` 闭合。下面只处理普通水平的轻量多段线 `LWPOLYLINE`，范围、重心和逆序重画例题都假定是**直线段**。旧式 `POLYLINE` 的顶点需另读子实体，带圆弧的边还要考虑凸度。

`entget` 的结果中每个顶点都对应一项 10。`assoc` 只能找到第一项，所以让 `foreach` 看完每一项。每次 `cons` 都加到最前面，最后用 `reverse` 恢复原顺序。

```lisp
(defun vertices (e / data item pts)
  (setq data (entget e))
  (if (= (field-of 0 data) "LWPOLYLINE")
    (foreach item data
      (if (= (car item) 10)
        (setq pts (cons (cdr item) pts)))))
  (reverse pts))

(defun bounds (e / pts p xmin ymin xmax ymax)
  (if (setq pts (vertices e))
    (progn
      (setq xmin (caar pts) xmax xmin
            ymin (cadar pts) ymax ymin)
      (foreach p (cdr pts)
        (setq xmin (min xmin (car p)) xmax (max xmax (car p))
              ymin (min ymin (cadr p)) ymax (max ymax (cadr p))))
      (list xmin ymin xmax ymax))))
```

执行 `(setq e (car (entsel)))` 并选中矩形。`(vertices e)` 应有四个点，`(bounds e)` 应为 `(0.0 0.0 4.0 2.0)`。`caar` 就是先取第一个点、再取它的横坐标。用第一个点初始化极值，整幅图都在负坐标区时也能算对。

复习题的「颠倒多段线」可以先试 `(draw-ring (reverse (vertices e)))`。新旧轮廓重合，用 `(vertices (entlast))` 看顺序。这个示例重画的是闭合直边轮廓，原有宽度、图层等不会逐项复制。要保留原对象并倒转方向，可直接试 `REVERSE`。做统计前删掉练习副本，避免重复计数。

### 重心要按面积加权

三角形三个顶点取平均就是重心。一般多边形如果在同一条边上多加一个顶点，图形没变，顶点平均值却会变。作业 11 求均匀薄片的面重心，可以把每条有向边和原点组成一个三角形，按带符号的面积加权。

设一条边从 $p=(x_i,y_i)$ 到 $q=(x_{i+1},y_{i+1})$，记 $k_i=x_i y_{i+1}-x_{i+1}y_i$。它是小三角形带符号面积的两倍，小三角形重心为 $(p+q)/3$。累加时必须包含末点回到首点的那条边。

$$
S=\frac{|\sum k_i|}{2},\qquad
G=\frac{\sum (p+q)k_i}{3\sum k_i}
$$

```lisp
(defun closed-lw (data)
  (and (= (field-of 0 data) "LWPOLYLINE")
       (= 1 (logand 1 (field-of 70 data)))))

(defun centroid (e / pts p q k total sx sy)
  (if (and (closed-lw (entget e))
           (setq pts (vertices e)) (>= (length pts) 3))
    (progn
      (setq p (last pts) total 0.0 sx 0.0 sy 0.0)
      (foreach q pts
        (setq k (- (* (car p) (cadr q)) (* (car q) (cadr p)))
              total (+ total k)
              sx (+ sx (* (+ (car p) (car q)) k))
              sy (+ sy (* (+ (cadr p) (cadr q)) k))
              p q))
      (if (not (equal total 0.0 1e-10))
        (list (/ sx (* 3.0 total)) (/ sy (* 3.0 total)))))))
```

`(centroid e)` 应为 (2,1)。初始 `p` 取末点，所以第一轮就处理闭合边。反向走时分子分母同时变号，重心不变。只对无自交、无孔的简单直边多边形用此例。凹多边形的面重心也可能在图形外。测区坐标很大时，可先减去首点作为局部坐标再算，最后把首点加回去，以减少大数相减的误差。

## 坐标文件的导出与展点

### 选择一个块，导出同层所有块

课件第 73～77 页。`(open path "r")` 只读，`"w"` 新建或覆盖，`"a"` 追加。`read-line` 读一行，到文件尾返回 `nil`。`write-line` 写一行并换行。用完要 `close`。路径可写 `"D:/cad/points.txt"` 或 `"D:\\cad\\points.txt"`。下面让你自己选新文件名，别覆盖原始点表。

作业 12 分成四步。点一个样本，取层名，用 `on-layer` 扩大成整层选择集，逐项写入。这里约定每行为「名称,北坐标,东坐标」，名称不含逗号和换行。若老师要 CAD 的 x、y 顺序，交换两个坐标表达式。

```lisp
(defun point-row (name p)
  (strcat name "," (rtos (cadr p) 2 4) "," (rtos (car p) 2 4)))

(defun export-layer (kind code / hit data ss path fp i)
  (if (and (setq hit (entsel "\nPick sample: "))
           (setq data (entget (car hit)))
           (= (field-of 0 data) kind)
           (setq ss (on-layer (field-of 8 data) kind))
           (setq path (getfiled "Output" "" "txt" 1))
           (setq fp (open path "w")))
    (progn
      (setq i 0)
      (repeat (sslength ss)
        (setq data (entget (ssname ss i)))
        (write-line (point-row (field-of code data) (label-pt data)) fp)
        (setq i (1+ i)))
      (close fp)
      (princ (strcat "\nRows: " (itoa i))))
    (princ "\nCheck sample, selection or file."))
  (princ))

(defun c:bb () (export-layer "INSERT" 2))
(defun c:tt () (export-layer "TEXT" 1))
```

用上一讲的 `KZD` 块插在 (10,20)，再在同层插入一个不同名的普通块。运行 `BB` 点第一个，文件应有两行，其中一行相当于 `KZD,20,10`。题目说「同层所有块」，所以不按块名过滤。这里导出定义名，属性值 P01 需要另读属性实体。`TT` 做相同的事，只换了类型和内容组码。

要输出多段线顶点，在已打开输出文件、`e` 为所选多段线时，用 `(foreach p (vertices e) (write-line (point-row "V" p) fp))` 替代上面的 `repeat`。每个顶点一行，闭合边需要再列首点时单独补写。

### 逗号分隔坐标文件展点

用文本编辑器存一个无表头的 `points.txt`。格式沿用上面的约定，单位用十进制小数。

```text
P01,20,10
P02,20,50
P03,50,50
```

`substr` 的起点从 **1** 数，`(substr "ABCDE" 2 2)` 得 `"BC"`。下面用 `vl-string-search` 找逗号，它的位置从 **0** 数。比如 `P01,20,10` 的第一个逗号位置为 3，下一字段要从 `substr` 的第 5 个字符取起。`distof` 按十进制解析，失败返回 `nil`，可跳过坏行。`read` 只读一个 Lisp 表达式，不适合直接拆这一行。

```lisp
(defun row-point (line / i rest j north east)
  (if (and (setq i (vl-string-search "," line))
           (setq rest (substr line (+ i 2)))
           (setq j (vl-string-search "," rest))
           (setq north (distof (substr rest 1 j) 2))
           (setq east (distof (substr rest (+ j 2)) 2)))
    (list east north)))

(defun c:plotpts (/ path fp line p n bad)
  (if (and (setq path (getfiled "Points" "" "txt" 0))
           (setq fp (open path "r")))
    (progn
      (setq n 0 bad 0)
      (while (setq line (read-line fp))
        (if (setq p (row-point line))
          (progn
            (command "_.POINT" "_non" p)
            (setq n (1+ n)))
          (setq bad (1+ bad))))
      (close fp)
      (princ (strcat "\nPoints=" (itoa n) " skipped=" (itoa bad)))))
  (princ))
```

先输入 `(row-point "P01,20,10")`，应得 `(10.0 20.0)`。再运行 `PLOTPTS`，应显示 3 个有效点、0 个跳过。`ZOOM` 看全图，`PTYPE` 改明显的点样式。用 `NOD` 捕捉量距，第一段 40，第二段 30。若方向颠倒，检查文件列顺序。

## 成批修改与统计

### 修改注记要把表写回图中

课件第 78～82 页。先看单个对象。假设 `data` 是一条字高为 4 的单行文字的实体表。

```lisp
(setq old (assoc 40 data))
(setq new (cons 40 7.5))
(setq data (subst new old data))
(entmod data)
```

四步依次是找旧项 `(40 . 4.0)`、构造新项、得到替换后的表、写回数据库。`subst` 的参数是**新、旧、原表**。只做到第三步，屏幕上的字高不会变。`entmod` 返回 `nil` 时检查图层是否上锁、字段类型是否正确。

作业 13 的区间在课件中留下了空档，**3 ≤ h < 5 暂保留原值**。作业 14 只改第一个字符，`strcase` 默认转大写，加第二参数 `T` 转小写。`(substr txt 2)` 保留第二个字符开始的全部内容，所以 T12 可以保住两位数字。

```lisp
(defun std-h (h)
  (cond
    ((and (> h 0) (< h 3)) 2.0)
    ((and (>= h 5) (< h 10)) 7.5)
    ((>= h 10) 12.5)
    (T h)))

(defun std-name (txt / pair)
  (setq pair (assoc (strcase (substr txt 1 1))
                    '(("H" . "混") ("J" . "坚") ("T" . "砼"))))
  (if pair (strcat (cdr pair) (substr txt 2)) txt))

(defun edit-texts (lay code factor / ss i e data old v val count)
  (setq count 0)
  (if (setq ss (on-layer lay "TEXT"))
    (progn
      (setq i 0)
      (repeat (sslength ss)
        (setq e (ssname ss i) data (entget e)
              old (assoc code data) v (cdr old)
              val (cond ((= code 1) (std-name v))
                        (factor (* v factor))
                        (T (std-h v))))
        (if (and (not (equal v val))
                 (entmod (subst (cons code val) old data)))
          (progn (entupd e) (setq count (1+ count))))
        (setq i (1+ i)))))
  count)

(defun fix-height (lay) (edit-texts lay 40 nil))
(defun fix-name (lay) (edit-texts lay 1 nil))
```

在 `ZJ` 层放三条单行文字，内容为 `H5`、`j6`、`T12`，字高分别为 2.5、4、10。调用 `(fix-height "ZJ")` 应改两条，结果为 2、4、12.5。调用 `(fix-name "ZJ")` 应改三条，得到混5、坚6、砼12。再次运行应返回 0。乱码时先区分源文件编码问题和文字样式缺字问题。

变式「字高扩大 1.5 倍」用 `(edit-texts "ZJ" 40 1.5)`，会在当前值上再乘一次。若题目要求整体缩放实体，则要选定不动的基点 `p`，在循环内调用 `(command "_.SCALE" e "" "_non" p 1.5)`。不同对象的组码 10 含义不同，不能一律当作几何中心。

### 指定层的多段线和圆分别有多大

课件第 83～84 页。作业 15 的解法是把「取一个、读面积、加到总数」放到循环里。先分开累加，最后就可以按要求返回总和或输出分类表。这里仅统计模型中闭合、有效、无自交的轻量多段线和圆。`logand` 检查闭合位，因此 70 为 129 的闭合线也能计入。

```lisp
(defun areas-of (ss / i e data poly circ)
  (setq i 0 poly 0.0 circ 0.0)
  (if ss
    (repeat (sslength ss)
      (setq e (ssname ss i) data (entget e))
      (cond
        ((= (field-of 0 data) "CIRCLE")
         (setq circ (+ circ (* pi (expt (field-of 40 data) 2)))))
        ((closed-lw data)
         (command "_.AREA" "_Object" e)
         (setq poly (+ poly (getvar "AREA")))))
      (setq i (1+ i))))
  (list poly circ))

(defun layer-areas (lay)
  (areas-of (on-layer lay "LWPOLYLINE,CIRCLE")))

(defun total-area (lay / sums)
  (setq sums (layer-areas lay))
  (+ (car sums) (cadr sums)))

(defun area-csv (lay / sums path fp)
  (setq sums (layer-areas lay))
  (if (and (setq path (getfiled "Save" "mjtj.csv" "csv" 1))
           (setq fp (open path "w")))
    (progn
      (write-line "type,area" fp)
      (write-line (strcat "LWPOLYLINE," (rtos (car sums) 2 4)) fp)
      (write-line (strcat "CIRCLE," (rtos (cadr sums) 2 4)) fp)
      (close fp)
      sums)))
```

新建 `TEST` 层，画一个 4 × 3 的闭合矩形，一个半径 2 的圆和一条开口多段线。`(layer-areas "TEST")` 应得约 `(12.0 12.5664)`，`(total-area "TEST")` 约 24.5664。`(area-csv "TEST")` 选新文件保存，用文本编辑器核对两行数据。若只统计手选对象，用 `(areas-of (ssget))`。

**面积和与覆盖面积是两道题。** 两栋房屋重叠，直接累加会算两次重叠部分。求地块内房屋实际覆盖面积时，`_WP` 可能漏跨界房屋，`_CP` 会把跨界房屋整栋选进来。可先在副本上用面域把房屋合并，再与地块求交，最后量面积。按注记分类还要先建立房屋与注记的对应关系，检查一房多注和漏注，不能按两个选择集的下标直接配对。

## 对话框入门

课件第 85～86 页只要求编写一个对话框程序。下面补一个可独立练习的作业 16 示例，输入半径，点确定后在命令行输出圆面积。`.dcl` 描述控件，`.lsp` 负责取值和计算。

将下面内容另存为 `circle.dcl`，不要放进 Lisp 文件。

```text
circle_calc : dialog {
  label = "Circle area";
  : edit_box { label = "Radius"; key = "rad"; edit_width = 12; }
  ok_cancel;
}
```

把下一段追加到 `practice.lsp` 并重新加载。`circle_calc` 必须和对话框名称相同，`rad` 必须和输入框的键名相同。

```lisp
(defun c:dlgarea (/ path id result raw r)
  (if (and (setq path (getfiled "Choose DCL" "" "dcl" 0))
           (setq id (load_dialog path)) (> id 0))
    (progn
      (if (new_dialog "circle_calc" id)
        (progn
          (set_tile "rad" "2")
          (action_tile "accept"
            "(setq raw (get_tile \"rad\")) (done_dialog 1)")
          (action_tile "cancel" "(done_dialog 0)")
          (setq result (start_dialog))))
      (unload_dialog id)
      (if (equal result 1)
        (if (and (setq r (distof raw 2)) (> r 0))
          (princ (rtos (* pi r r) 2 4))
          (princ "\nInvalid radius.")))))
  (princ))
```

运行 `DLGAREA`，选择 `circle.dcl`，保留 2 并确定，应看到 12.5664。再运行一次点取消，应直接退出。按 [Autodesk 对话框调用顺序](https://help.autodesk.com/cloudhelp/2023/ENU/AutoCAD-AutoLISP/files/GUID-FD32ADB3-F16E-42AA-BD37-53259B824AAB.htm)，加载文件后先确认能建立指定对话框，再绑定按钮、启动。要在关闭前用 `get_tile` 读到字符串，关闭后再处理数值。

## 上机排错和自测

### 先找第一处错误

| 现象 | 先做哪一步 |
| --- | --- |
| 未知命令 | 看 `APPLOAD` 是否成功，命令名有无 `c:`，普通函数要用括号调用 |
| `no function definition` | 查函数名拼写、前置函数是否加载、数据表是否漏掉单引号 |
| `malformed list` 或多余右括号 | 从最近改过的 `defun` 开始对齐括号，检查中文引号、漏引号和分号后的代码 |
| `bad argument type`，末尾出现 `nil` | 在出错前 `(print 变量)`，依次查是否取消输入、选择集为空、组码不存在、函数末尾没返回值 |
| `too few arguments` | 检查 `ssname` 有没有集合和序号两个参数，`cons` 有没有组码和值 |
| 命令行一直在问下一点或选择对象 | `Esc` 退出，按 `F2` 看最后一个提示。检查 `""`、闭合选项、文字样式固定高度 |
| 图形有偏差或多出一条边 | 检查角度用度还是弧度、点序、捕捉、Z 值和坐标列顺序 |
| 文件空白、坐标少一列 | 检查 `open` 返回值、每次写入是否传了 `fp`、最后有没有 `close` |

### 不看代码做一次小题

1. 写一个普通函数，参数为两个点，返回中点。用 (−2,4)、(6,10) 验算，应得 (2,7)。再写命令取两点，标出长度 10。卡住就查 `mid2`、`edge-note` 和 `TEST34`。
2. 在 `FW` 层画 4 × 3 和 5 × 2 的两个闭合矩形、一个半径 1 的圆，另在 `ZD` 层画一个大矩形。只统计 `FW`，多段线合计 22，总计约 25.1416。再改成手选，检查变化的是哪一步。
3. 在 `ZJ` 层放 `H5`、`J6`、`T12` 和 `A1`，另在别层放 `H9`。先改名再输出同层文字坐标。文件应有四行，`A1` 不变，别层的 `H9` 不出现。

拿到新题先在纸上写一行「输入是什么，处理一个对象要做什么，最后交什么」。只要能先让一个对象算对，接下来就能决定外面应该套 `while`、`foreach` 还是 `repeat`。
