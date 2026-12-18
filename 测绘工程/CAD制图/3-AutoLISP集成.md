# 3 AutoLISP 集成

> [!caution]
> 
> 整理中，本页含未经人类审编的 LLM 生成初稿。

## 输入与数据转换

| 表达式                       | 返回值                            |
| ---------------------------- | --------------------------------- |
| `(getint "\n点号：")`        | 整数                              |
| `(getreal "\n高程：")`       | 实数                              |
| `(getstring T "\n说明：")`   | 字符串，`T` 允许包含空格          |
| `(getpoint "\n起点：")`      | 点坐标表                          |
| `(getpoint p "\n终点：")`    | 以 p 为基点显示橡皮筋线，返回新点 |
| `(getcorner p "\n对角点：")` | 拖出矩形框，返回另一角点          |
| `(getdist p "\n距离：")`     | 键入的距离或从 p 量取的距离       |
| `(getangle "\n角度：")`      | 以弧度表示的角                    |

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

| 组码           | 含义                                                   |
| -------------- | ------------------------------------------------------ |
| `-1`、`0`、`8` | 实体名、实体类型、图层名                               |
| `1`            | `TEXT` 的文字内容                                      |
| `2`            | `INSERT` 的块名                                        |
| `10`           | `LINE` 起点、`CIRCLE` 圆心、块插入点、轻量多段线顶点等 |
| `11`           | `LINE` 终点、对齐文字的另一定位点等                    |
| `40`           | 圆的半径、文字的字高等                                 |
| `50`           | 单行文字的旋转角，单位为弧度                           |
| `70`           | 标志位。轻量多段线最低位为 1 表示闭合                  |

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
