target triple = "x86_64-unknown-linux-gnu"
define i64 @chess_kernel(i64 %a, i64 %b) nounwind {
entry:
  %scaled = shl i64 %b, 2
  %sum = add i64 %a, %scaled
  %out = add i64 %sum, 5
  ret i64 %out
}
