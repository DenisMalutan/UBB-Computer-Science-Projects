
; L1: Recursive programming in Lisp - Problem 10

; a) Product of all numerical atoms from a list, at superficial level
; l = the input list (which can contain numbers, symbols, and sublists)
; Mathematical model:
;   product_superficial(l1 l2 ... ln) =
;       { 1, if n = 0    ; Base case: empty list -> 1
;       { l1 * product_superficial(l2 ... ln),  if numberp(l1)  ; Head is a number -> multiply it
;       { product_superficial(l2 ... ln), otherwise ; Head is not a number -> skip it

(defun product-superficial (l)
  (cond
    ((null l) 1)
    ((numberp (car l)) (* (car l) (product-superficial (cdr l))))
    (t (product-superficial (cdr l)))))



; b) Replace the first occurrence of an element E in a list with O
; e = the element to find and replace (matches E in the problem statement)
;
; o = the other (new) element to put in its place (matches O in the problem statement)
;
; l = the input list.
;
; Mathematical model:
;   replace_first(e, o, l1 l2 ... ln) =
;       { [], if n = 0 ; Base case: reached end without finding e -> return empty list
;       { o U l2 ... ln,  if l1 = e ; Found first match -> replace head with o, attach rest as-is, stop
;       { l1 U replace_first(e, o, l2 ... ln),  otherwise ; No match yet -> keep head and keep searching in tail


(defun replace-first (e o l)
  (cond
    ((null l) nil)
    ((equal (car l) e) (cons o (cdr l)))
    (t (cons (car l) (replace-first e o (cdr l))))))



; c) Compute the result of an arithmetic expression in preorder
; (eval-op op a b)
;   a = the first number (left operand)
;   b = the second number (right operand)
;
; (reduce-step l)
;   l = the list holding the current preorder expression being simplified
;
; (eval-preorder l)
;   l = the input list representing the full preorder arithmetic expression
; Mathematical models:
;   eval_op(op, a, b) =  ; computes one binary operation
;       { a + b,  if op = '+'
;       { a - b,  if op = '-'
;       { a * b,  if op = '*'
;       { a / b,  if op = '/'
;
;   reduce_step(l1 l2 ... ln) =   ; scans the list once and simplifies every (op num1 num2)
;       { [],  if n = 0   -- empty list -> return empty list (base case)
;       { eval_op(l1, l2, l3) U reduce_step(l4 ... ln),   if n >= 3 and not number p(l1) and number p(l2) and number p(l3)
;              ; found (operator num1 num2) -> compute result, skip all 3, continue on rest
;       { l1 U reduce_step(l2 ... ln), otherwise  ; not ready to compute -> keep 1st element and move to the next one
;
;   eval_preorder(l1 l2 ... ln) =  ; repeats reduce-step until only one number is left
;       { [],  if n = 0 ; If l is empty -> nil
;       { l1,  if n = 1 ; If there is only 1 element left -> return l1
;       { eval_preorder(reduce_step(l1 l2 ... ln)), otherwise

(defun eval-op (op a b)
  (cond
    ((equal op '+) (+ a b))
    ((equal op '-) (- a b))
    ((equal op '*) (* a b))
    ((equal op '/) (/ a b))))

(defun reduce-step (l)
  (cond
    ((null l) nil)
    ((and (not (numberp (car l)))
          (numberp (cadr l))
          (numberp (caddr l)))
     (cons (eval-op (car l) (cadr l) (caddr l))
           (reduce-step (cdddr l))))
    (t (cons (car l) (reduce-step (cdr l))))))

(defun eval-preorder (l)
  (cond
    ((null l) nil)
    ((null (cdr l)) (car l))
    (t (eval-preorder (reduce-step l)))))



; d) Produce the list of pairs (atom n), where atom appears n times.
;(count-occ e l)
;   e = the element (atom) whose occurrences we are counting
;   l = the list we are searching through
;
; (remove-all e l)
;   e = the element (atom) we want to delete completely.
;   l = the list we are deleting it from
; (atom-freq l)
;   l = the input list of atoms
;
; Mathematical models:
;   count_occ(e, l1 l2 ... ln) = ; helper function: counts occurrences of e in l 
;       { 0,  if n = 0 ; Empty list -> 0
;       { 1 + count_occ(e, l2 ... ln), if l1 = e ; Head equals e -> 1 + count-occ(e, tail)
;       { count_occ(e, l2 ... ln), otherwise
;
;   remove_all(e, l1 l2 ... ln) = ; helper func: removes every e from l
;       { [], if n = 0 ; empty list
;       { remove_all(e, l2 ... ln), if l1 = e ; head = e -> skip, recurse on tail
;       { l1 U remove_all(e, l2 ... ln),  otherwise ; keep head with cons, recurse
;
;   atom_freq(l1 l2 ... ln) = ; builds the list of pairs
;       { [],  if n = 0 ; empty list
;       { [l1, count_occ(l1, l1 ... ln)] U atom_freq(remove_all(l1, l2 ... ln)),   otherwise
;               ; create the pair, remove remaining copies of elements in the list,  attaches the pair to the front of the recursive result


(defun count-occ (e l)
  (cond
    ((null l) 0)
    ((equal (car l) e) (+ 1 (count-occ e (cdr l))))
    (t (count-occ e (cdr l)))))

(defun remove-all (e l)
  (cond
    ((null l) nil)
    ((equal (car l) e) (remove-all e (cdr l)))
    (t (cons (car l) (remove-all e (cdr l))))))

(defun atom-freq (l)
  (cond
    ((null l) nil)
    (t (cons (list (car l) (count-occ (car l) l))
             (atom-freq (remove-all (car l) (cdr l)))))))