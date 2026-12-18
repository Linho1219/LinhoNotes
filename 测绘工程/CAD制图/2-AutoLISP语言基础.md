# 2 AutoLISP 语言基础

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
> _——摘自 Wikipedia，有修改_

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

`foreach` 依次取**列表**中各项，类似于 JavaScript 的 `for...of` 或 C++ 的范围 `for`，适合已有坐标表、数字表等。语法为：

```lisp
(foreach 循环变量 列表 表达式1 表达式2 ...)
```

所以我们接下来就介绍 AutoLISP 中的列表。

## 列表

我们已经知道，`(3 4 0)` 作为表达式会尝试调用名为 `3` 的函数，并不是表。

AutoLISP 中有两种构造表的方式：

- `(list 元素1 元素2 ...)` 使用值构造列表
- `'(元素1 元素2 ...)` 不求值，直接由符号组成列表

```lisp
(setq x 3 y 4)
'(x y)              ; (X Y)
(setq p (list x y)) ; (3 4)
```

在我们的使用场景下绝大部分时候应该使用 `list`。不过二者元素都是字面量时效果是相同的，而且 `'()` 更短，此时用 `'()` 却是也可以。

> [!note]
>
> **所以 `'()` 里到底是什么？**
>
> 这部分内容不是我们的主线任务，**但它确实是 Lisp 中的一个核心概念：符号（Symbol）和求值（Evaluation）是两件事**。`'(x y)` 里的 `x` 和 `y` 是两个 Symbol 对象，也就是符号本身。
>
> `'` 实际上是 `quote` 的语法糖：
>
> ```lisp
> 'x
> ; 等价于
> (quote x)
> 
> '(x y)
> ; 等价于
> (quote (x y))
> ```
>
> 可以使用 `type` 检查其类型，得到 `SYM`，也就是符号：
>
> ```lisp
> (type 'x) ; SYM
> ```
>
> 我们在 `(setq x 3 y 4)` 时，本质上是将符号 `x` 与值 `3` 关联、符号 `y` 与值 `4` 关联。再 `(setq x 100)`，改变 `x` 关联的值，不改变 `x` 本身。
>
> Lisp 的代码和数据采用相同的列表结构表示，`'` 的作用是阻止表达式立即求值，转而直接返回本身。这是 Lisp 中元编程（Metaprogramming）的基础：**Lisp 可以把程序当作普通数据结构来构造、修改、组合，最后再交给解释器执行**。例如，保存一段表达式以按需求值，也可以直接修改表达式。
>
> ```lisp
> (setq x 3)
> (setq y 4)
> (setq expr '(+ x y))
> 
> (eval expr) ; 3+4=7
> 
> (setq x 6)
> (eval expr) ; 6+4=10
> 
> (setq expr (append expr '(3))) ; (+ x y 3) 
> (eval expr) ; 6+4+3=13
> ```
>
> 运行时甚至可以动态生成函数并定义到环境中。
>
> 这是 Lisp 语言家族非常悠久的传统。早期 Lisp 就有 `quote`、`eval` 和宏等机制。后来 Common Lisp 将宏系统发展得相当成熟，甚至可以在编译期转换程序结构，AutoLISP 则保留了其中相当有代表性的一部分机制。
>
> 这部分内容我们点到为止，如果读者有兴趣，不妨自行查找其他资料学习。

## 表与点坐标

要表示数据，在左括号前加单引号，禁止求值。要用变量的**值**构造表，用 `list`。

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
